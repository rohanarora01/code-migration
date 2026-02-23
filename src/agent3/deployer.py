"""
Agent 3: Power BI Deployer - FIXED VERSION
Uses Tabular Editor to inject measures into Power BI Desktop.
"""
import json
import os
import platform
import subprocess
from pathlib import Path
from datetime import datetime
from typing import List, Dict, Any, Optional

try:
    from dotenv import load_dotenv
    load_dotenv()
except ImportError:
    pass

from ..utils.logger import get_logger


class PowerBIDeployer:
    """
    Deploys DAX measures to Power BI using Tabular Editor CLI or scripts.
    Generates C# scripts for one-click deployment.
    """

    def __init__(self, tabular_editor_path: Optional[str] = None):
        self.logger = get_logger(__name__)
        self.results = {"api": None, "file": None}
        self.te_path = tabular_editor_path or self._find_tabular_editor()

    def _find_tabular_editor(self) -> Optional[str]:
        """Try to find Tabular Editor installation."""
        possible_paths = [
            r"C:\Program Files\Tabular Editor\TabularEditor.exe",
            r"C:\Program Files (x86)\Tabular Editor\TabularEditor.exe",
            r"C:\Program Files\Tabular Editor 3\TabularEditor3.exe",
            r"C:\Program Files (x86)\Tabular Editor 3\TabularEditor3.exe",
        ]
        for path in possible_paths:
            if Path(path).exists():
                return path
        return None

    def deploy(self, 
               measures: List[Dict], 
               workspace_id: str = None,
               dataset_id: str = None,
               mode: str = "auto") -> Dict[str, Any]:
        """
        Deploy measures to Power BI.

        Args:
            measures: List of measure dictionaries from Agent 2
            workspace_id: Optional Power BI workspace ID
            dataset_id: Optional Power BI dataset ID  
            mode: Deployment mode ("auto", "file", "api")

        Returns:
            Dictionary with deployment results and file paths
        """
        print(f"\\n{'='*60}")
        print("AGENT 3: DEPLOYING TO POWER BI")
        print(f"{'='*60}")

        valid_measures = [m for m in measures if m.get('is_valid', True)]
        print(f"📊 Found {len(valid_measures)} valid DAX measures to deploy")

        if not valid_measures:
            return {"success": False, "error": "No valid measures to deploy"}

        # Generate files for manual import (most reliable)
        print(f"\\n📦 Generating Power BI import files...")
        file_result = self._generate_files(valid_measures)

        if file_result.get("success"):
            print(f"✅ Files generated successfully!")
            self._print_next_steps(file_result)
            return file_result

        return {"success": False, "error": "Deployment failed"}

    def deploy_measures(self, measures: List[Dict], **kwargs) -> Dict[str, Any]:
        """
        Convenience alias for deploy() method.
        Matches the signature expected by main.py
        """
        return self.deploy(measures, **kwargs)

    def _generate_files(self, measures: List[Dict]) -> Dict:
        """Generate all necessary files for Power BI import."""
        try:
            output_dir = Path("data/output")
            output_dir.mkdir(parents=True, exist_ok=True)

            files_created = {}

            # 1. Create DAX file for manual copy-paste
            dax_file = self._create_dax_file(measures, output_dir)
            files_created['dax'] = str(dax_file)

            # 2. Create Tabular Editor C# script (ONE-CLICK DEPLOYMENT) - FIXED
            te_script = self._create_te_script(measures, output_dir)
            files_created['tabular_editor_script'] = str(te_script)

            # 3. Create JSON export
            json_file = output_dir / "measures.json"
            with open(json_file, 'w', encoding='utf-8') as f:
                json.dump(measures, f, indent=2)
            files_created['json'] = str(json_file)

            # 4. Create TMSL script for advanced users
            tmsl_file = self._create_tmsl_file(measures, output_dir)
            files_created['tmsl'] = str(tmsl_file)

            # 5. Create deployment guide
            guide_file = self._create_deployment_guide(measures, output_dir, files_created)
            files_created['guide'] = str(guide_file)

            # Open output folder (cross-platform)
            self._open_output_folder(output_dir)

            return {
                "success": True,
                "method": "file",
                "file_path": str(te_script),  # Primary file is now TE script
                "measure_count": len(measures),
                "files_created": files_created,
                "tabular_editor_detected": self.te_path is not None
            }

        except Exception as e:
            self.logger.error(f"File generation error: {e}")
            return {"success": False, "error": str(e)}

    def _create_te_script(self, measures: List[Dict], output_dir: Path) -> Path:
        """
        Create Tabular Editor C# script for ONE-CLICK deployment.
        FIXED: Proper C# structure with single try-catch block.
        """
        script_file = output_dir / "deploy_measures.cs"

        lines = []
        lines.append("// Tabular Editor C# Script - FIXED VERSION")
        lines.append("// Generated by Agent 3 - Power BI Deployer")
        lines.append(f"// Date: {datetime.now().isoformat()}")
        lines.append(f"// Measures: {len(measures)}")
        lines.append("")
        lines.append("// ════════════════════════════════════════════════════════════")
        lines.append("// ONE-CLICK DEPLOYMENT INSTRUCTIONS:")
        lines.append("// 1. Open Power BI Desktop with your dataset")
        lines.append("// 2. Go to External Tools → Tabular Editor")
        lines.append("// 3. In Tabular Editor: Advanced → Advanced Scripting")
        lines.append("// 4. Copy-paste this entire script")
        lines.append("// 5. Click 'Run' (play button)")
        lines.append("// 6. Return to Power BI - measures will be there!")
        lines.append("// ════════════════════════════════════════════════════════════")
        lines.append("")
        lines.append("// Error handling wrapper")
        lines.append("try {")
        lines.append("")

        # Table creation
        lines.append("    // Create or get the Celonis_Measures table")
        lines.append('    var table = Model.Tables.FindByName("Celonis_Measures");')
        lines.append("    if (table == null) {")
        lines.append('        Info("Creating Celonis_Measures table...");')
        lines.append('        table = Model.AddTable("Celonis_Measures");')
        lines.append("        ")
        lines.append("        // Add a dummy column to make the table valid")
        lines.append('        var dummyColumn = table.AddCalculatedColumn("Column1");')
        lines.append('        dummyColumn.Expression = "\\"Data\\"";')
        lines.append('        dummyColumn.IsHidden = true;')
        lines.append("        ")
        lines.append('        table.Description = "Table containing Celonis migrated KPIs";')
        lines.append('        Info("Table created successfully");')
        lines.append("    } else {")
        lines.append('        Info("Found existing Celonis_Measures table");')
        lines.append("    }")
        lines.append("")

        # Add each measure - all inside the SAME try block
        for i, m in enumerate(measures, 1):
            if not m.get('is_valid', True):
                continue

            name = m.get('kpi_name', f'Measure_{i}').replace('"', '\\"')
            
            # Escape DAX for C# verbatim string
            dax = m.get('dax_code', 'BLANK()')
            dax = dax.replace('"', '""')
            dax = dax.replace('\n', ' ').replace('\r', ' ')
            
            desc = m.get('explanation', '').replace('"', '\\"')
            category = m.get('category', 'Celonis KPIs').replace('"', '\\"')

            lines.append(f"    // Measure {i}: {name}")
            lines.append(f'    {{')
            lines.append(f'        var existingM{i} = table.Measures.FindByName("{name}");')
            lines.append(f'        if (existingM{i} != null) {{')
            lines.append(f'            Info("Updating existing measure: {name}");')
            lines.append(f'            existingM{i}.Expression = @"{dax}";')
            lines.append(f'        }} else {{')
            lines.append(f'            Info("Creating new measure: {name}");')
            lines.append(f'            var m{i} = table.AddMeasure("{name}");')
            lines.append(f'            m{i}.Expression = @"{dax}";')
            lines.append(f'            m{i}.DisplayFolder = "{category}";')

            if desc:
                lines.append(f'            m{i}.Description = "{desc}";')

            lines.append(f'        }}')
            lines.append(f'    }}')
            lines.append("")

        # Close the single try block
        lines.append('    Info("✅ All measures deployed!");')
        lines.append('    Info("Press Ctrl+S in Tabular Editor to save changes.");')
        lines.append("}")
        lines.append("catch (Exception ex) {")
        lines.append('    Error("Script failed: " + ex.Message);')
        lines.append("}")

        script_content = '\n'.join(lines)

        with open(script_file, 'w', encoding='utf-8') as f:
            f.write(script_content)

        return script_file

    def _create_dax_file(self, measures: List[Dict], output_dir: Path) -> Path:
        """Create formatted DAX file for manual copy-paste (backup method)."""
        dax_file = output_dir / "celonis_measures.dax"

        with open(dax_file, 'w', encoding='utf-8') as f:
            f.write("--" + "="*78 + '\n')
            f.write("-- CELONIS → POWER BI MIGRATION\\n")
            f.write(f"-- Generated: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\\n")
            f.write(f"-- Total Measures: {len(measures)}\\n")
            f.write("--" + "="*78 + "\\n\\n")

            f.write("-- INSTRUCTIONS (Manual Method):\\n")
            f.write("-- 1. Open Power BI Desktop\\n")
            f.write("-- 2. Create a table: Home → Enter Data → type 'Data' → Load\\n")
            f.write("-- 3. Rename table to 'Celonis_Measures'\\n")
            f.write("-- 4. Go to External Tools → Tabular Editor\\n")
            f.write("-- 5. In Tabular Editor, right-click on 'Celonis_Measures' table\\n")
            f.write("-- 6. Select 'Create New' → 'Measure'\\n")
            f.write("-- 7. Copy-paste each MEASURE block below\\n")
            f.write("-- 8. Press Ctrl+S to save, then return to Power BI\\n")
            f.write("-- 9. Build your dashboard!\\n\\n")

            for i, m in enumerate(measures, 1):
                f.write('\n' + "--"*40 + '\n')
                f.write(f"-- MEASURE {i}: {m.get('kpi_name', 'Unnamed')}\\n")
                f.write(f"-- Description: {m.get('explanation', 'No description')}\\n")
                f.write(f"-- Original PQL: {m.get('original_pql', 'N/A')[:80]}...\\n")
                f.write("--"*40 + "\\n\\n")

                dax = m.get('dax_code', '')
                if not dax:
                    dax = "= BLANK()"
                if not dax.startswith('='):
                    dax = f"= {dax}"

                f.write(f"MEASURE 'Celonis_Measures'[{m['kpi_name']}] = \\n")
                dax_body = dax[2:] if dax.startswith('= ') else dax
                f.write(f"    {dax_body}\\n")

                if m.get('format'):
                    f.write(f'    FORMATSTRING = "{m["format"]}"\\n')

                category = m.get('category', 'Celonis KPIs')
                f.write(f'    DISPLAYFOLDER = "{category}"\\n')
                f.write('\n')

        return dax_file

    def _create_tmsl_file(self, measures: List[Dict], output_dir: Path) -> Path:
        """Create TMSL JSON for programmatic import."""
        tmsl_file = output_dir / "celonis_measures_tmsl.json"

        tmsl_measures = []
        for m in measures:
            dax = m.get('dax_code', '')
            if not dax.startswith('='):
                dax = f"= {dax}"

            measure_obj = {
                "name": m['kpi_name'][:100],
                "expression": dax,
                "formatString": m.get('format', 'General'),
                "displayFolder": m.get('category', 'Celonis KPIs')[:100]
            }

            if m.get('explanation'):
                measure_obj["description"] = m['explanation'][:200]

            tmsl_measures.append(measure_obj)

        tmsl = {
            "createOrReplace": {
                "object": {
                    "database": "Celonis_Migration",
                    "table": "Celonis_Measures"
                },
                "table": {
                    "name": "Celonis_Measures",
                    "columns": [
                        {
                            "name": "Index",
                            "dataType": "int64",
                            "isHidden": True
                        }
                    ],
                    "measures": tmsl_measures,
                    "partitions": [
                        {
                            "name": "Celonis_Measures",
                            "source": {
                                "type": "calculated",
                                "expression": "= {1}"
                            }
                        }
                    ]
                }
            }
        }

        with open(tmsl_file, 'w', encoding='utf-8') as f:
            json.dump(tmsl, f, indent=2)

        return tmsl_file

    def _create_deployment_guide(self, measures: List[Dict], output_dir: Path, files: Dict) -> Path:
        """Create comprehensive deployment guide."""
        guide_file = output_dir / "DEPLOYMENT_GUIDE.md"

        guide = f"""# Power BI Deployment Guide

## 🚀 Quick Start (Recommended): Tabular Editor One-Click

### Prerequisites
- [Tabular Editor](https://tabulareditor.com/) (Free version works)
- Power BI Desktop

### Steps
1. **Open Power BI Desktop** with your dataset
2. **Go to External Tools** → Tabular Editor
3. **In Tabular Editor**: Advanced → Advanced Scripting
4. **Open**: `{files.get('tabular_editor_script', 'deploy_measures.cs')}`
5. **Copy-paste** the entire content into the scripting window
6. **Click Run** (play button ▶️)
7. **Return to Power BI** - all measures will be in the `Celonis_Measures` table!

### If You Get Errors:
- **"Table not found"**: The script will auto-create it. If it fails, manually create a table first:
  1. In Power BI: Home → Enter Data
  2. Type any value, click Load
  3. Rename table to "Celonis_Measures"
  4. Run the script again

- **"Measure already exists"**: The script will update it automatically

- **"Invalid expression"**: Check that your DAX formulas are valid

## 📊 Alternative Methods

### Method 2: Manual DAX Import
Use `{files.get('dax', 'celonis_measures.dax')}` if you prefer manual copy-paste.

### Method 3: TMSL/SSMS (Enterprise)
Use `{files.get('tmsl', 'celonis_measures_tmsl.json')}` with SQL Server Management Studio.
Requires Power BI Premium workspace with XMLA endpoint.

## 📁 Generated Files

| File | Purpose |
|------|---------|
| `deploy_measures.cs` | **Tabular Editor C# script** - One-click deployment |
| `celonis_measures.dax` | Manual DAX formulas |
| `celonis_measures_tmsl.json` | TMSL for SSMS/Premium |
| `measures.json` | Raw data export |

## 📈 Measures Deployed ({len(measures)} total)

"""

        for i, m in enumerate(measures, 1):
            guide += f"\\n### {i}. {m.get('kpi_name', 'Unnamed')}\\n"
            guide += f"- **Description**: {m.get('explanation', 'N/A')}\\n"
            guide += f"- **Category**: {m.get('category', 'Celonis KPIs')}\\n"
            guide += f"- **Original PQL**: `{m.get('original_pql', 'N/A')[:100]}`\\n"

        guide += """
## 🛠️ Troubleshooting

### "Nothing happens when I run the script"
1. Check the **Info** panel in Tabular Editor for messages
2. Ensure you're connected to Power BI (check window title)
3. Try saving the model manually (Ctrl+S) before running script

### "Table created but no measures"
1. Check the **Error** panel in Tabular Editor
2. Verify DAX syntax in the generated .dax file
3. Try creating one measure manually to test

### "Measures appear in TE but not in Power BI"
1. Press **Ctrl+S** in Tabular Editor to save
2. Return to Power BI and wait a few seconds
3. Check the **Data** pane on the right
4. Try refreshing the model (Ctrl+Shift+F5)

### DAX syntax errors
- Check the original PQL formula in Celonis
- Verify table/column names match your Power BI dataset
- Use the .dax file to debug individual measures

## 🎯 Next Steps

1. **Create Visualizations**: Use the deployed measures in your reports
2. **Add Filters**: Connect slicers to your Celonis data
3. **Publish**: Publish to Power BI Service when ready

---
*Generated by Agent 3 - Celonis Migration Tool*
"""

        with open(guide_file, 'w', encoding='utf-8') as f:
            f.write(guide)

        return guide_file

    def _open_output_folder(self, output_dir: Path):
        """Open output folder cross-platform."""
        try:
            if platform.system() == 'Windows':
                os.startfile(output_dir.absolute())
            elif platform.system() == 'Darwin':  # macOS
                subprocess.run(['open', output_dir.absolute()])
            else:  # Linux
                subprocess.run(['xdg-open', output_dir.absolute()])
        except Exception as e:
            self.logger.warning(f"Could not open output folder: {e}")

    def _print_next_steps(self, result: Dict):
        """Print clear next steps for the user."""
        print(f"\\n🚀 NEXT STEPS TO CREATE DASHBOARD:")
        print(f"   1. Open Power BI Desktop")
        print(f"   2. Go to External Tools → Tabular Editor")
        print(f"   3. Open: {result['files_created']['tabular_editor_script']}")
        print(f"   4. Copy the script content")
        print(f"   5. In Tabular Editor: Advanced → Advanced Scripting")
        print(f"   6. Paste and click Run ▶️")
        print(f"   7. Return to Power BI - measures will be deployed!")
        print(f"\\n📖 See {result['files_created']['guide']} for detailed instructions")


def deploy_measures(measures: List[Dict], **kwargs) -> Dict[str, Any]:
    """Convenience function for one-line deployment."""
    deployer = PowerBIDeployer()
    return deployer.deploy(measures, **kwargs)