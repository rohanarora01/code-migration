"""
Celonis to PowerBI API - Power BI optimized format
"""
import sys
from pathlib import Path
import json
from datetime import datetime

path = '/home/r01arora'
if path not in sys.path:
    sys.path.insert(0, path)

from flask import Flask, jsonify, Response, request

app = Flask(__name__)

DATA_DIR = Path("/home/r01arora")


def load_json_file(filename):
    """Load JSON file safely."""
    filepath = DATA_DIR / filename
    if filepath.exists():
        try:
            with open(filepath, 'r', encoding='utf-8') as f:
                return json.load(f)
        except Exception as e:
            return None
    return None


@app.after_request
def after_request(response):
    response.headers.add('Access-Control-Allow-Origin', '*')
    response.headers.add('Access-Control-Allow-Headers', 'Content-Type')
    response.headers.add('Access-Control-Allow-Methods', 'GET')
    return response


@app.route('/')
def home():
    return jsonify({
        "service": "Celonis to PowerBI API",
        "version": "3.1",
        "status": "running",
        "endpoints": {
            "kpis": "/kpis",
            "transformations": "/transformations", 
            "data": "/data?type=kpis (recommended for Power BI)",
            "data_model": "/data-model",
            "measures_csv": "/measures.csv"
        }
    })


@app.route('/data')
def get_data():
    """Generic data endpoint - use ?type=kpis or ?type=transformations"""
    data_type = request.args.get('type', 'kpis')
    
    if data_type == 'kpis':
        data = load_json_file("translated_kpis_sql.json")
        name = "kpis"
    elif data_type == 'transformations':
        data = load_json_file("processed_transformations.json")
        name = "transformations"
    else:
        return jsonify({"error": "Invalid type. Use ?type=kpis or ?type=transformations"}), 400
    
    if data and isinstance(data, list):
        # Wrap in object with data key - easier for Power BI
        return jsonify({"name": name, "count": len(data), "data": data})
    
    return jsonify({"name": name, "count": 0, "data": []})


@app.route('/kpis')
def get_kpis():
    """Get all KPIs - wrapped in object for Power BI."""
    data = load_json_file("translated_kpis_sql.json")
    if data and isinstance(data, list):
        return jsonify({"kpis": data})
    return jsonify({"kpis": []})


@app.route('/transformations')
def get_transformations():
    """Get all SQL transformations - wrapped in object for Power BI."""
    data = load_json_file("processed_transformations.json")
    if data and isinstance(data, list):
        return jsonify({"transformations": data})
    return jsonify({"transformations": []})


@app.route('/data-model')
def get_data_model():
    """Get data model with tables and relationships."""
    package = load_json_file("powerbi_package.json")
    if package and isinstance(package, dict):
        semantic = package.get('semantic_model', {})
        return jsonify({
            "tables": semantic.get('tables', []),
            "relationships": semantic.get('relationships', [])
        })
    
    data = load_json_file("data_model_sql.json")
    if data:
        return jsonify(data)
    
    return jsonify({"tables": [], "relationships": []})


@app.route('/measures.csv')
def get_measures_csv():
    """Download measures as CSV file."""
    csv_file = DATA_DIR / "measures_import.csv"
    if csv_file.exists():
        try:
            with open(csv_file, 'r', encoding='utf-8') as f:
                content = f.read()
            return Response(
                content,
                mimetype='text/csv',
                headers={"Content-disposition": "attachment; filename=powerbi_measures.csv"}
            )
        except:
            pass
    return jsonify({"error": "CSV not found"}), 404


if __name__ == '__main__':
    app.run()
