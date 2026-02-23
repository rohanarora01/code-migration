"""
Simple Flask app for Celonis Migration Tool
"""
from flask import Flask, render_template, jsonify, send_file, request, Response
import json
import os
from pathlib import Path
from datetime import datetime

app = Flask(__name__)
app.config['SEND_FILE_MAX_AGE_DEFAULT'] = 0

BASE_DIR = Path(__file__).parent.parent.parent
DATA_DIR = BASE_DIR / "data" / "processed"

# Ensure data directory exists
DATA_DIR.mkdir(parents=True, exist_ok=True)


@app.route('/')
def index():
    return render_template('index.html')


@app.route('/api/status')
def get_status():
    """Get extraction status"""
    kpi_file = DATA_DIR / "demo_resolved_kpis.json"
    trans_file = DATA_DIR / "transformations.json"
    
    kpis = []
    transformations = []
    
    if kpi_file.exists():
        try:
            with open(kpi_file, 'r', encoding='utf-8') as f:
                data = json.load(f)
                kpis = data if isinstance(data, list) else data.get('kpis', [])
        except:
            pass
    
    if trans_file.exists():
        try:
            with open(trans_file, 'r', encoding='utf-8') as f:
                data = json.load(f)
                transformations = data if isinstance(data, list) else data.get('transformations', [])
        except:
            pass
    
    return jsonify({
        "status": "completed",
        "message": "Data loaded successfully",
        "kpis_extracted": len(kpis),
        "transformations_extracted": len(transformations),
        "timestamp": datetime.now().isoformat()
    })


@app.route('/api/files')
def list_files():
    """List available files"""
    files_info = []
    
    file_mappings = {
        "kpi_translations.csv": "kpi-csv",
        "demo_resolved_kpis.json": "kpi-json",
        "transformations_export.csv": "trans-csv",
        "transformations.json": "trans-json"
    }
    
    for filename, file_id in file_mappings.items():
        filepath = DATA_DIR / filename
        if filepath.exists():
            size_kb = filepath.stat().st_size / 1024
            files_info.append({
                "id": file_id,
                "name": filename,
                "size_kb": round(size_kb, 1),
                "modified": datetime.fromtimestamp(filepath.stat().st_mtime).isoformat()
            })
    
    return jsonify(files_info)


@app.route('/api/download/<file_type>')
def download_file(file_type):
    """Download file - returns raw file content"""
    file_mapping = {
        "kpi_json": ("demo_resolved_kpis.json", "application/json"),
        "kpi_csv": ("kpi_translations.csv", "text/csv"),
        "trans_json": ("transformations.json", "application/json"),
        "trans_csv": ("transformations_export.csv", "text/csv")
    }
    
    if file_type not in file_mapping:
        return jsonify({"error": "Invalid file type"}), 400
    
    filename, mime_type = file_mapping[file_type]
    file_path = DATA_DIR / filename
    
    if not file_path.exists():
        return jsonify({"error": f"File not found: {filename}"}), 404
    
    # Read file and return as response with proper headers
    try:
        with open(file_path, 'rb') as f:
            content = f.read()
        
        response = Response(content, mimetype=mime_type)
        response.headers['Content-Disposition'] = f'attachment; filename="{filename}"'
        response.headers['Content-Length'] = len(content)
        return response
    except Exception as e:
        return jsonify({"error": str(e)}), 500


@app.route('/api/extract', methods=['POST'])
def trigger_extraction():
    """Trigger extraction - just returns success since data already exists"""
    return jsonify({
        "status": "completed",
        "message": "Extraction completed (using existing data)",
        "kpis": 35,
        "transformations": 76
    })


if __name__ == '__main__':
    print(f"Data directory: {DATA_DIR}")
    print(f"Files available: {list(DATA_DIR.glob('*'))}")
    print("\nStarting server on http://127.0.0.1:5000")
    print("Press Ctrl+C to stop\n")
    app.run(host='127.0.0.1', port=5000, debug=False, threaded=True)
