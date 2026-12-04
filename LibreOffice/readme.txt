WF1 BRUSH TIRE MODEL — LIBREOFFICE CALC
Public release v1.0
=====================================

GET STARTED
1. Extract the entire package. Open WF1 Tire Model.ods in LibreOffice Calc.
   Keep the workbook and its accompanying JS/JSON files together.
2. Start on Guide and Tire Setup. Edit the existing input cells. Normal
   formula calculations do not require macros. F9 recalculates;
   Ctrl+Shift+F9 forces full recalculation.
3. Allow trusted document macros for the Native Controls buttons. The
   native Basic/UNO module is embedded; WF1Native.bas is a readable source
   copy, not a file that must be installed. If needed, use Tools > Macros >
   Run Macro > WF1 Tire Model > Standard > WF1Native (wording may vary).
4. Install Node.js LTS only for binary imports. If node is not on PATH,
   set Native Controls B7 to its full executable path (for example,
   C:\Program Files\nodejs\node.exe). Import .vpdp and .vtif/.vtir;
   choose the exact surface/profile key in Tire Setup K4 or a row in
   Import Library and apply the profile. Front/rear imports populate
   the matching axle but do not automatically apply a dynamics profile.
5. Use Tire Setup B54 or Apply bristles for the count (2–64 per full
   contact patch). Recalculate after editing.

MODEL AND COMPATIBILITY
Uses OpenDocument 1.2, native Basic/UNO and formula-driven charts. The
local solver supports TSF/DSF and LDS/TSS. Parameter Matrix describes
which parameters activate or bypass each branch. Friction, Combined
Sweep and Bristle Debug use the local rigid-brush model; Excel-specific
legacy flexible-carcass and camber comparison functions are not included.
Combined Sweep has 17 signed angle and 17 signed ratio traces. Momentum
uses local-bristle moments, pneumatic trail and signed rolling resistance.
Corresponding public data tables are aligned with the Excel edition;
additional helper cells support native calculations. Chart appearance may
vary. #N/A can intentionally hide undefined or unused data points.

If a chart seems incomplete, recalculate and check the source data. If a
macro fails, check document macro trust and the Node.js path if importing.
You can always enter the model parameters manually. See Model Math for
physical limits and ../Wiki/index.html for detailed explanations. The
native editions are not full-feature-parity substitutes for Excel's
legacy VBA comparisons.

LICENSE
See ../LICENSE and ../THIRD_PARTY_NOTICES.md.
