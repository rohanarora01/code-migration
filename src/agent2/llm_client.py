# llm_client.py - COMPLETE REPLACEMENT
"""
Groq LLM client with STRICT prompts that forbid SQL syntax.
"""
import os
import re
from typing import Dict, Optional

from langchain_groq import ChatGroq
from langchain_core.prompts import ChatPromptTemplate


class GroqLLMClient:
    """
    Client for Groq LLM API - STRICT mode to prevent SQL in DAX.
    """
    
    def __init__(self, api_key: Optional[str] = None, model: str = "llama-3.3-70b-versatile"):
        self.api_key = api_key or os.getenv("GROQ_API_KEY")
        if not self.api_key:
            raise ValueError("GROQ_API_KEY not provided")
        
        self.model = model
        self.llm = ChatGroq(
            model=model,
            groq_api_key=self.api_key,
            temperature=0.0,  # Zero temperature for strict consistency
            max_tokens=1024
        )
        self._setup_prompt()
    
    def _setup_prompt(self):
        """Setup STRICT translation prompt - FORBIDS SQL syntax."""
        self.prompt = ChatPromptTemplate.from_template(
            """You are a PQL to DAX translator. Output VALID DAX code only.

ABSOLUTE RULES - NEVER VIOLATE:
1. NEVER use SQL: NO CASE, NO WHEN, NO THEN, NO END
2. NEVER use: KPI(), INDEX_ORDER(), PU_SUM(), DOMAIN_TABLE(), FILTER KPI
3. NEVER use: 'Table'[Table][Column] - use 'Table'[Column] only
4. NEVER start with "Measure Name =" - output expression only
5. ALWAYS use CALCULATE with FILTER for conditional counts
6. ALWAYS use RANKX for rankings, never INDEX_ORDER
7. ALWAYS use DIVIDE for division
8. ALWAYS qualify columns: 'TableName'[ColumnName]

PQL PATTERNS → DAX:
- COUNT(CASE WHEN condition THEN col END) → CALCULATE(DISTINCTCOUNT('Table'[col]), FILTER('Table', condition))
- COUNT(DISTINCT x) → DISTINCTCOUNT('Table'[x])
- KPI('Table'[name]) → [name]
- INDEX_ORDER(PU_SUM(DOMAIN_TABLE(col), val), DESC) → RANKX(ALL('Table'[col]), CALCULATE(SUM('Table'[val])), , DESC)
- FILTER KPI(x) > 0; → IF([x] > 0, 1, 0)
- condition1 && condition2 → use && for AND
- TO_DATE('2025-03-31') → DATE(2025, 3, 31)

INPUT:
KPI Name: {kpi_name}
PQL: {pql_formula}

OUTPUT ONLY THE DAX EXPRESSION, NO MARKDOWN, NO EXPLANATION:
"""
        )

    def translate(self, pql_formula: str, kpi_name: str) -> Dict:
        """
        Translate with strict validation.
        """
        try:
            messages = self.prompt.format_messages(
                kpi_name=kpi_name,
                pql_formula=pql_formula
            )
            
            response = self.llm.invoke(messages)
            content = response.content.strip()
            
            # Clean up
            dax_code = self._clean_response(content)
            
            # Immediate rejection if SQL detected
            if self._contains_sql(dax_code):
                return {
                    'success': False,
                    'dax_code': '',
                    'explanation': 'LLM produced SQL syntax',
                    'error': 'CASE/WHEN/THEN/END detected in output'
                }
            
            return {
                'success': True,
                'dax_code': dax_code,
                'explanation': f'Translated via {self.model}',
                'error': ''
            }
            
        except Exception as e:
            return {
                'success': False,
                'dax_code': '',
                'explanation': 'LLM call failed',
                'error': str(e)
            }
    
    def _clean_response(self, content: str) -> str:
        """Remove markdown and clean up."""
        # Remove markdown code blocks
        content = re.sub(r'```dax\s*', '', content)
        content = re.sub(r'```\s*', '', content)
        
        # Remove "Measure Name =" prefix
        content = re.sub(r'^\s*Measure\s+\w+\s*=\s*', '', content, flags=re.IGNORECASE)
        
        return content.strip()
    
    def _contains_sql(self, dax_code: str) -> bool:
        """Check for SQL keywords that shouldn't be in DAX."""
        sql_keywords = ['CASE', 'WHEN', 'THEN', 'END']
        upper_dax = dax_code.upper()
        return any(kw in upper_dax for kw in sql_keywords)