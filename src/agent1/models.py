"""
Data models for Agent 1 using Pydantic for validation - Enhanced version.
"""
from datetime import datetime
from typing import Dict, List, Optional, Any
from pydantic import BaseModel, Field


class CelonisKPI(BaseModel):
    """
    Represents a single KPI or Attribute extracted from Celonis.
    """
    
    kpi_id: str = Field(..., description="Unique identifier")
    name: str = Field(..., description="Display name")
    pql_formula: str = Field(..., description="PQL formula/query")
    description: Optional[str] = Field(default="", description="Description")
    record_id: str = Field(..., description="Parent record/component ID")
    attribute_type: str = Field(..., description="KPI, Attribute, Filter, or Component")
    raw_metadata: Dict[str, Any] = Field(default_factory=dict, description="Original object data")
    extracted_at: datetime = Field(default_factory=datetime.now, description="Extraction timestamp")
    
    class Config:
        json_encoders = {
            datetime: lambda v: v.isoformat()
        }


class TableRelationship(BaseModel):
    """Represents a relationship between tables."""
    from_table: str
    to_table: str
    from_column: str
    to_column: str
    relationship_type: str = "Unknown"


class DataModelSchema(BaseModel):
    """Represents the schema of a Data Model."""
    data_model_id: str
    data_model_name: str
    tables: List[Dict[str, Any]] = []
    relationships: List[TableRelationship] = []


class CelonisTransformation(BaseModel):
    """
    Represents a Transformation from Celonis Data Model with rich metadata.
    """
    
    transformation_id: str = Field(..., description="Unique identifier")
    transformation_name: str = Field(..., description="Display name")
    source_table: Optional[str] = Field(default="", description="Source table name(s), comma-separated")
    target_table: Optional[str] = Field(default="", description="Target table name")
    sql_code: str = Field(..., description="Original Celonis SQL transformation logic")
    description: Optional[str] = Field(default="", description="Description")
    transformation_type: str = Field(default="SQL", description="Type: CREATE_TABLE, INSERT, MERGE, etc.")
    data_model_id: str = Field(..., description="Parent Data Model ID")
    raw_metadata: Dict[str, Any] = Field(default_factory=dict, description="Rich metadata including lineage")
    extracted_at: datetime = Field(default_factory=datetime.now, description="Extraction timestamp")
    
    class Config:
        json_encoders = {
            datetime: lambda v: v.isoformat()
        }


class ExtractionResult(BaseModel):
    """
    Container for extraction results with statistics and lineage.
    """
    
    kpis: List[CelonisKPI] = Field(default_factory=list)
    transformations: List[CelonisTransformation] = Field(default_factory=list)
    data_model_schemas: List[DataModelSchema] = Field(default_factory=list)
    total_count: int = Field(default=0)
    by_type: Dict[str, int] = Field(default_factory=dict)
    by_record: Dict[str, int] = Field(default_factory=dict)
    errors: List[str] = Field(default_factory=list)
    started_at: datetime = Field(default_factory=datetime.now)
    completed_at: Optional[datetime] = None
    lineage_report: Optional[Dict[str, Any]] = Field(default=None, description="Transformation lineage")
    
    def add_kpi(self, kpi: CelonisKPI):
        """Add KPI and update statistics."""
        self.kpis.append(kpi)
        self.total_count += 1
        self.by_type[kpi.attribute_type] = self.by_type.get(kpi.attribute_type, 0) + 1
        self.by_record[kpi.record_id] = self.by_record.get(kpi.record_id, 0) + 1
    
    def add_transformation(self, transformation: CelonisTransformation):
        """Add Transformation and update statistics."""
        self.transformations.append(transformation)
        self.total_count += 1
        trans_type = transformation.transformation_type
        self.by_type[trans_type] = self.by_type.get(trans_type, 0) + 1
        self.by_record[transformation.data_model_id] = self.by_record.get(transformation.data_model_id, 0) + 1
    
    def finalize(self, lineage_report: Optional[Dict] = None):
        """Mark extraction as complete."""
        self.completed_at = datetime.now()
        if lineage_report:
            self.lineage_report = lineage_report
    
    @property
    def duration_seconds(self) -> float:
        """Calculate extraction duration."""
        end = self.completed_at or datetime.now()
        return (end - self.started_at).total_seconds()
    
    def get_summary(self) -> Dict[str, Any]:
        """Get comprehensive extraction summary."""
        return {
            'duration_seconds': self.duration_seconds,
            'total_items': self.total_count,
            'kpis_count': len(self.kpis),
            'transformations_count': len(self.transformations),
            'schemas_count': len(self.data_model_schemas),
            'by_type': self.by_type,
            'errors_count': len(self.errors),
            'has_lineage': self.lineage_report is not None
        }