# Source organization

- `VBA/`: readable UTF-8 exports from the actual embedded Excel VBA project. Workbook/worksheet object modules and the chart-event class are included for inspection; the text files are not intended for automatic bulk import into VBA. The workbook is the runnable source of truth. The text exports are provided for review; the working embedded project is preserved.
- `Excel/` at the repository root contains the PowerShell, CMD, JavaScript and JSON files used by the Excel controls and import tools.
- `LibreOffice/` and `OpenOffice/` at the repository root contain the native Basic source (`WF1Native.bas`) and Node.js import bridge with the accompanying reader/schema. Each ODS workbook contains its own executable Basic module.

The original toolkit code is under the MIT license. Consult the root third-party notices for external references. Do not import object-module text as ordinary `.bas` modules.
