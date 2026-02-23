"""
Agent 2 API - PowerBI Integration Server
"""
from flask import Flask, jsonify, request, Response
import json
import os
import csv
import io
import sys
import glob
from datetime import datetime
from pathlib import Path

app = Flask(__name__)

API_KEY = os.environ.get('RAPIDAPI_KEY', 'your-rapidapi-key-here')
HOME_DIR = Path.home()

def find_file(filename):
    """Find file in multiple locations."""
    possible_paths = [
        HOME_DIR / filename,  # PythonAnywhere home
        Path("data/processed") / filename,  # Local
        Path(__file__).parent / filename,  # Same dir as API
    ]
    for path in possible_paths:
        if path.exists():
            return path
    return None

@app.route('/')
def home():
    return jsonify({
        "service": "Agent 2 - PowerBI Integration API",
        "version": "2.0.0",
        "endpoints": ["/table", "/data-model", "/kpis", "/health", "/transformations"]
    })

@app.route('/health')
def health():
    return jsonify({
        "status": "healthy",
        "timestamp": datetime.now().isoformat()
    })

@app.route('/table', methods=['GET'])
def get_table():
    """Get KPIs table - returns flat array for PowerBI."""
    # Look for KPI files
    possible_files = [
        "translated_kpis_sql_flat.json",
        "translated_kpis_sql.json",
        "powerbi_data.json",
    ]
    
    for filename in possible_files:
        file_path = find_file(filename)
        if file_path:
            with open(file_path) as f:
                data = json.load(f)
            
            # Extract KPIs array
            if isinstance(data, list):
                kpis = data
            elif isinstance(data, dict):
                kpis = data.get('kpis', data.get('data', []))
            else:
                kpis = []
            
            # Add source column for PowerBI and return flat array
            for kpi in kpis:
                kpi['source'] = 'celonis_kpis'
            return jsonify(kpis)  # Flat array for PowerBI
    
    return jsonify({"error": "No KPI data found"}), 404

@app.route('/data-model', methods=['GET'])
def get_data_model():
    """Get Data Model - returns flat array of tables for PowerBI."""
    # Look for package files first
    package_files = [
        "powerbi_package.json",
        "powerbi_package_latest.json",
    ]
    
    for filename in package_files:
        file_path = find_file(filename)
        if file_path:
            with open(file_path) as f:
                package = json.load(f)
            
            # Extract tables
            tables = []
            if 'semantic_model' in package:
                tables = package['semantic_model'].get('tables', [])
            elif 'data_model' in package:
                tables = package['data_model'].get('tables', [])
            
            if tables:
                # Add source column for PowerBI and return flat array
                for table in tables:
                    table['source'] = 'celonis_datamodel'
                return jsonify(tables)  # Flat array for PowerBI
    
    # Fallback: Check for raw data model
    raw_model_path = find_file("data_model_sql.json")
    if raw_model_path:
        with open(raw_model_path) as f:
            raw_data = json.load(f)
        
        tables = raw_data.get('tables', [])
        if tables:
            for table in tables:
                table['source'] = 'celonis_datamodel'
            return jsonify(tables)  # Flat array for PowerBI
    
    return jsonify([])  # Return empty array, not object

@app.route('/transformations', methods=['GET'])
def get_transformations():
    """Get SQL transformations - returns flat array for PowerBI."""
    trans_file = find_file("processed_transformations.json")
    
    if trans_file:
        with open(trans_file) as f:
            data = json.load(f)
        
        # Handle different structures
        if isinstance(data, list):
            transformations = data
        elif isinstance(data, dict):
            transformations = data.get('transformations', data.get('data', []))
        else:
            transformations = []
        
        # Add source column for PowerBI and return flat array
        for trans in transformations:
            trans['source'] = 'celonis_transformations'
        return jsonify(transformations)  # Flat array for PowerBI
    
    return jsonify([])  # Return empty array

@app.route('/kpis', methods=['GET'])
def get_kpis():
    """Alias for /table."""
    return get_table()

if __name__ == '__main__':
    port = int(os.environ.get('PORT', 5000))
    app.run(host='0.0.0.0', port=port, debug=True)