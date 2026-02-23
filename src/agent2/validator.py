import re
from typing import Tuple, List


class DAXValidator:
    """
    STRICT DAX validation.
    Rejects SQL leakage, broken expressions, and empty outputs.
    """

    def validate(self, dax_code: str) -> Tuple[bool, List[str]]:
        errors = []

        if not dax_code or dax_code.strip() == "":
            return False, ["Empty DAX expression"]

        # Reject SQL syntax
        sql_keywords = ["CASE ", " WHEN ", " THEN ", " END ", "ELSE "]
        if any(x in dax_code.upper() for x in sql_keywords):
            errors.append("SQL syntax detected (CASE/WHEN/THEN/END/ELSE)")

        # Reject semicolons
        if ";" in dax_code:
            errors.append("Semicolon detected - DAX doesn't use semicolons")

        # Parentheses check
        open_parens = dax_code.count("(")
        close_parens = dax_code.count(")")
        if open_parens != close_parens:
            errors.append(f"Unbalanced parentheses: {open_parens} open, {close_parens} close")

        # Brackets check
        open_brackets = dax_code.count("[")
        close_brackets = dax_code.count("]")
        if open_brackets != close_brackets:
            errors.append(f"Unbalanced brackets: {open_brackets} open, {close_brackets} close")

        # Must contain real DAX function (expanded list)
        valid_functions = [
            'CALCULATE', 'SUM', 'DIVIDE', 'RANKX', 'IF', 'COUNT', 'AVERAGE', 
            'DISTINCTCOUNT', 'SUMX', 'COUNTROWS', 'COUNTX', 'AVERAGEX',
            'FILTER', 'ALL', 'ALLEXCEPT', 'ALLSELECTED', 'VALUES',
            'MAX', 'MIN', 'MAXX', 'MINX', 'PRODUCT', 'PRODUCTX',
            'BLANK', 'ISBLANK', 'NOT', 'AND', 'OR', 'IN',
            'DATE', 'TODAY', 'NOW', 'DATEDIFF', 'YEAR', 'MONTH', 'DAY'
        ]
        pattern = r"\b(" + "|".join(valid_functions) + r")\b"
        if not re.search(pattern, dax_code, re.IGNORECASE):
            errors.append("No valid DAX function detected")

        # Check for common mistakes
        # Double quotes instead of single quotes for table names
        if re.search(r'"\w+"\[', dax_code):
            errors.append("Double quotes used for table name - use single quotes: 'Table'[Column]")

        # Missing table name in column reference - FIXED REGEX with raw string
        if re.search(r'(?<![\w\'"])\[\w+\]', dax_code):
            errors.append("Column reference without table name - use 'Table'[Column]")

        # Check for proper FILTER syntax - FIXED REGEX with raw string
        filter_matches = re.findall(r'FILTER\s*\(\s*([^,]+),', dax_code, re.IGNORECASE)
        for match in filter_matches:
            match_stripped = match.strip()
            # Check if it's properly quoted with single quotes
            if not (match_stripped.startswith("'") and "'" in match_stripped[1:]):
                # Allow table names that are already valid measures or variables
                if not match_stripped.startswith("[") and not match_stripped.startswith("VAR "):
                    errors.append(f"FILTER table argument should be quoted: '{match_stripped}'")

        return len(errors) == 0, errors