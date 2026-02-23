#!/usr/bin/env python3
"""
Launch the Web Application
"""
import subprocess
import sys
import webbrowser
import time
from pathlib import Path

def main():
    print("""
    ============================================================
       CELONIS TO POWER BI - WEB APPLICATION
    ============================================================
    
    Starting server...
    URL: http://localhost:5000
    
    Press Ctrl+C to stop
    ============================================================
    """)
    
    # Check if required files exist
    required_files = [
        "src/api/app.py",
        "src/api/templates/index.html"
    ]
    
    for file in required_files:
        if not Path(file).exists():
            print(f"[ERROR] Required file not found: {file}")
            sys.exit(1)
    
    # Open browser after a short delay
    def open_browser():
        time.sleep(2)
        webbrowser.open('http://localhost:5000')
    
    import threading
    browser_thread = threading.Thread(target=open_browser)
    browser_thread.daemon = True
    browser_thread.start()
    
    # Start Flask server
    try:
        subprocess.run([sys.executable, "src/api/app.py"])
    except KeyboardInterrupt:
        print("\n\n[OK] Server stopped")
        sys.exit(0)

if __name__ == "__main__":
    main()
