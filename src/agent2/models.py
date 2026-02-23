# models.py - UPDATED FOR AGENT 1 INTEGRATION
"""
Data models for Agent 2 - PowerBI Integration.
Handles both KPI translations and Data Model from Agent 1.
"""
from datetime import datetime
from typing import Dict, List, Optional, Any
from pydantic import BaseModel, Field


class DAXMeasure(BaseModel):
    """Represents a translated SQL measure from PQL KPI."""

    kpi_id: str = Field(..., description="Original KPI ID")
    kpi_name: str = Field(..., description="Original KPI name")
    original_pql: str = Field(..., description="Original PQL formula")
    sql_code: str = Field(..., description="Translated SQL code")
    explanation: str = Field(default="", description="Translation explanation")
    is_valid: bool = Field(default=False, description="Whether SQL is syntactically valid")
    translation_method: str = Field(default="RULE", description="RULE, LLM, FALLBACK, or ERROR")
    error_message: Optional[str] = Field(default=None, description="Error if failed")
    translated_at: datetime = Field(default_factory=datetime.now)

    # PowerBI specific
    dax_expression: str = Field(default="", description="Converted DAX for PowerBI")
    format_string: str = Field(default="General", description="Number format")

    class Config:
        json_encoders = {
            datetime: lambda v: v.isoformat()
        }


class DataModelColumn(BaseModel):
    """Column definition in data model."""
    name: str
    data_type: str = Field(default="Unknown", alias="type")
    is_key: bool = Field(default=False, alias="isKey")
    is_nullable: bool = True
    source_column: Optional[str] = None

    class Config:
        populate_by_name = True
        extra = "allow"  # Allow extra fields from Agent 1


class DataModelTable(BaseModel):
    """Represents a table in the data model from Agent 1."""

    table_name: str = Field(..., description="Table name", alias="name")
    sql_definition: str = Field(default="", description="CREATE TABLE/VIEW SQL")
    source_query: str = Field(default="", description="Source SELECT query")
    columns: List[DataModelColumn] = Field(default_factory=list)
    source_tables: List[str] = Field(default_factory=list, description="Source Celonis tables")
    is_directquery: bool = True

    # PowerBI specific
    m_expression: str = Field(default="", description="PowerBI M language expression")
    partition_mode: str = Field(default="DirectQuery", description="Import or DirectQuery")

    class Config:
        populate_by_name = True
        extra = "allow"  # Allow extra fields from Agent 1


class DataModelRelationship(BaseModel):
    """Relationship between tables."""
    from_table: str
    from_column: str
    to_table: str
    to_column: str
    relationship_type: str = Field(default="ManyToOne")  # ManyToOne, OneToOne, ManyToMany
    is_active: bool = True

    class Config:
        extra = "allow"


class DataModelSchema(BaseModel):
    """Complete data model from Agent 1."""

    tables: List[DataModelTable] = Field(default_factory=list)
    relationships: List[DataModelRelationship] = Field(default_factory=list)
    relationships_sql: str = Field(default="", description="SQL to create relationships")
    semantic_layer: Dict[str, Any] = Field(default_factory=dict, description="Business logic layer")

    @property
    def table_names(self) -> List[str]:
        return [t.table_name for t in self.tables]


class PowerBIMeasure(BaseModel):
    """Measure formatted for PowerBI."""
    name: str
    expression: str  # DAX or SQL depending on mode
    format_string: str = "General"
    description: str = ""
    display_folder: str = "KPIs"
    is_hidden: bool = False


class PowerBITable(BaseModel):
    """Table formatted for PowerBI TMSL."""
    name: str
    columns: List[Dict[str, Any]]
    partitions: List[Dict[str, Any]]
    measures: List[PowerBIMeasure] = Field(default_factory=list)
    relationships: List[DataModelRelationship] = Field(default_factory=list)


class TranslationResult(BaseModel):
    """Container for translation batch results."""

    measures: List[DAXMeasure] = Field(default_factory=list)
    total_count: int = Field(default=0)
    successful_count: int = Field(default=0)
    failed_count: int = Field(default=0)
    by_method: Dict[str, int] = Field(default_factory=dict)
    started_at: datetime = Field(default_factory=datetime.now)
    completed_at: Optional[datetime] = None

    def add_measure(self, measure: DAXMeasure):
        """Add a measure and update stats."""
        self.measures.append(measure)
        self.total_count += 1

        if measure.is_valid and measure.sql_code and not measure.sql_code.startswith("--"):
            self.successful_count += 1
        else:
            self.failed_count += 1

        self.by_method[measure.translation_method] = self.by_method.get(measure.translation_method, 0) + 1

    def finalize(self):
        self.completed_at = datetime.now()

    @property
    def duration_seconds(self) -> float:
        end = self.completed_at or datetime.now()
        return (end - self.started_at).total_seconds()

    @property
    def success_rate(self) -> float:
        """Calculate success percentage."""
        if self.total_count == 0:
            return 0.0
        return (self.successful_count / self.total_count) * 100


class PowerBIPackage(BaseModel):
    """Complete output package for PowerBI integration."""

    metadata: Dict[str, Any] = Field(default_factory=dict)
    connection: Dict[str, str] = Field(default_factory=dict)
    semantic_model: Dict[str, Any] = Field(default_factory=dict)
    kpi_definitions: List[DAXMeasure] = Field(default_factory=list)
    data_model: DataModelSchema = Field(default_factory=DataModelSchema)
    transformations: List[Dict[str, Any]] = Field(default_factory=list, description="SQL transformations from Celonis Data Model")
    import_instructions: Dict[str, Any] = Field(default_factory=dict)
    generated_at: datetime = Field(default_factory=datetime.now)

    class Config:
        json_encoders = {
            datetime: lambda v: v.isoformat()
        }


class Agent1Input(BaseModel):
    """Expected input structure from Agent 1."""

    kpis: List[Dict[str, Any]] = Field(default_factory=list)
    data_model: Optional[Dict[str, Any]] = None
    extraction_metadata: Dict[str, Any] = Field(default_factory=dict)