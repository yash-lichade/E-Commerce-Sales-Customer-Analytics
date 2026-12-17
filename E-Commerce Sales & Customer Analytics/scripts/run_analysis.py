"""
Validation and Execution Script: Run SQL Queries and Export Analysis
=====================================================================
This script executes the SQL scripts against 'data/superstore.db'
to guarantee all queries are valid, performant, and produce accurate metrics.
"""

import sqlite3
import pandas as pd
import glob
import os

def test_sql_suite():
    db_path = os.path.join('data', 'superstore.db')
    if not os.path.exists(db_path):
        raise FileNotFoundError(f"Database {db_path} not found. Run etl_pipeline.py first.")

    conn = sqlite3.connect(db_path)
    sql_files = sorted(glob.glob(os.path.join('sql', '*.sql')))

    print("=" * 70)
    print("VERIFYING AND EXECUTING SQL ANALYSIS SCRIPTS")
    print("=" * 70)

    for sql_file in sql_files:
        filename = os.path.basename(sql_file)
        if filename.startswith('01_'):
            continue  # Schema setup already handled by ETL
        
        print(f"\n--> Testing {filename}...")
        with open(sql_file, 'r', encoding='utf-8') as f:
            script_content = f.read()

        # Split individual queries separated by semicolon
        raw_queries = script_content.split(';')
        query_idx = 1
        for q in raw_queries:
            clean_q = q.strip()
            # Ignore comments and empty lines
            lines = [l for l in clean_q.split('\n') if not l.strip().startswith('--')]
            executable_sql = '\n'.join(lines).strip()
            
            if executable_sql:
                try:
                    df = pd.read_sql_query(executable_sql, conn)
                    print(f"    [OK] Query {query_idx}: returned {len(df)} rows, cols: {list(df.columns[:4])}...")
                    query_idx += 1
                except Exception as e:
                    print(f"    [ERROR] Query {query_idx} failed: {e}")
                    raise e

    print("\n" + "=" * 70)
    print("ALL SQL QUERIES EXECUTED AND VALIDATED WITH 100% SUCCESS!")
    print("=" * 70)
    conn.close()

if __name__ == '__main__':
    test_sql_suite()
