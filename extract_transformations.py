from pycelonis import get_celonis
import pandas as pd
import os
import re
import sys

CELONIS_TEAM_URL = 'https://ofi-benelux-partner-sandbox.eu-1.celonis.cloud' 
CELONIS_API_TOKEN = 'NjJmYTczM2EtMWY3My00MjBkLTk1ZDUtZWY4MGM2MjMwODQzOlBrcjFwd1VQK3NMczhGMUorRE1uNk9VOHlvZkhmVnQ5elNCdFRheGhHRG9v'

DATA_POOL_NAME = 'Outbound warehouse logistics'

GEMINI_API_KEY = "AIzaSyAeu4oa3xPmVmpM1psonOnWhEP05ovFEjA"

OUTPUT_FILE = 'Celonis_Transformations_Extracted.csv'


def extract_tables_regex(sql_text):
    """
    Fast regex extraction of table names (SAP-style) from SQL.
    Returns comma-separated list or 'N/A'.
    """
    if not sql_text or "[[ HIDDEN" in sql_text:
        return "N/A"

    pattern = r'(?i)(?:FROM|JOIN)\s+(?:["\[]?\w+["\]]?\.)?["\[]?([a-zA-Z0-9_]+)["\]]?'
    matches = re.findall(pattern, sql_text)

    keywords = {
        'SELECT', 'WHERE', 'ON', 'AND', 'OR', 'AS', 'LEFT', 'RIGHT',
        'INNER', 'OUTER', 'CROSS', 'LATERAL', 'GROUP', 'ORDER', 'BY'
    }
    unique_tables = sorted(set(m.upper() for m in matches if m.upper() not in keywords))
    return ", ".join(unique_tables) if unique_tables else "N/A"


def main():
    # 1. Connect to Celonis
    print(" Connecting to Celonis...")
    try:
        celonis = get_celonis(
            base_url=CELONIS_TEAM_URL,
            api_token=CELONIS_API_TOKEN,
            key_type="USER_KEY",
            permissions=False
        )
        pool = celonis.data_integration.get_data_pools().find(DATA_POOL_NAME)
        if not pool:
            raise ValueError(f"Data Pool '{DATA_POOL_NAME}' not found.")
        print(f"  Connected — Pool: {pool.name}")
    except Exception as e:
        print(f" Celonis connection failed: {e}", file=sys.stderr)
        sys.exit(1)

    # 2. Get all jobs
    print("\n🚀 Fetching jobs...")
    try:
        jobs = pool.get_jobs()
        print(f"   Found {len(jobs)} jobs.")
    except Exception as e:
        print(f" Failed to get jobs: {e}", file=sys.stderr)
        sys.exit(1)

    all_transformations = []

    for job in jobs:
        print(f" Processing job: {job.name}")

        try:
            tasks = job.get_tasks()
            for task in tasks:
                sql_content = ""
                status = "Success"

                # Try different attribute names for SQL (Celonis API varies)
                try:
                    if hasattr(task, 'get_statement'):
                        sql_content = task.get_statement()
                    elif hasattr(task, 'statement'):
                        sql_content = task.statement
                    elif hasattr(task, 'query'):
                        sql_content = task.query
                except Exception as e:
                    if "403" in str(e):
                        sql_content = "[[ HIDDEN BY CELONIS ]]"
                        status = "Locked Content"
                    else:
                        status = f"Error: {str(e)[:120]}"

                if sql_content is None:
                    sql_content = ""

                tables = extract_tables_regex(sql_content)

                all_transformations.append({
                    'Job_Name': job.name,
                    'Transformation_Name': task.name,
                    'SAP_Tables_Used': tables,
                    'Status': status,
                    'Raw_SQL': sql_content.strip() if sql_content else ""
                })

        except Exception as e:
            print(f"      ⚠️ Error in job {job.name}: {e}")

    # 3. Save to CSV
    if all_transformations:
        df = pd.DataFrame(all_transformations)
        df.to_csv(OUTPUT_FILE, index=False, encoding='utf-8')
        abs_path = os.path.abspath(OUTPUT_FILE)
        print(f"\n✅ Done! Extracted {len(df)} transformations.")
        print(f"   File saved → {abs_path}")

        # Console preview
        print("\nPreview (first 5 rows):")
        print(df.head(5)[['Job_Name', 'Transformation_Name', 'SAP_Tables_Used', 'Status']].to_string(index=False))
    else:
        print("\nNo transformations found.")


if __name__ == "__main__":
    if not GEMINI_API_KEY.strip():
        print("\nNote: This version extracts transformations only (no AI explanations).")
        print("If you later want Gemini summaries added back, paste your GEMINI_API_KEY and ask me!\n")
    main()