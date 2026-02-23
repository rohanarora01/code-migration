"""
Unit tests for Agent 1 extractor.
"""
import pytest
from pathlib import Path

from src.agent1.models import CelonisKPI, ExtractionResult


class TestCelonisKPI:
    """Test KPI model."""
    
    def test_kpi_creation(self):
        kpi = CelonisKPI(
            kpi_id="test-123",
            name="Test KPI",
            pql_formula="AVG(\"Column\")",
            description="Test description",
            record_id="record-1",
            attribute_type="KPI"
        )
        assert kpi.kpi_id == "test-123"
        assert kpi.name == "Test KPI"
    
    def test_kpi_serialization(self):
        kpi = CelonisKPI(
            kpi_id="test-123",
            name="Test KPI",
            pql_formula="SUM(\"Value\")",
            record_id="record-1",
            attribute_type="Component"
        )
        data = kpi.model_dump()
        assert data["kpi_id"] == "test-123"
        assert "extracted_at" in data


class TestExtractionResult:
    """Test result container."""
    
    def test_add_kpi(self):
        result = ExtractionResult()
        kpi = CelonisKPI(
            kpi_id="1",
            name="Test",
            pql_formula="1+1",
            record_id="r1",
            attribute_type="KPI"
        )
        result.add_kpi(kpi)
        
        assert result.total_count == 1
        assert result.by_type["KPI"] == 1
        assert result.by_record["r1"] == 1
    
    def test_duration(self):
        result = ExtractionResult()
        import time
        time.sleep(0.1)
        result.finalize()
        
        assert result.duration_seconds >= 0.1


if __name__ == "__main__":
    pytest.main([__file__, "-v"])