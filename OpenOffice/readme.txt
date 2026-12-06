WF1 BRUSH TIRE MODEL — OPENOFFICE CALC
Public release v1.1
=====================================

GET STARTED
1. Extract the entire package. Open WF1 Tire Model.ods in OpenOffice Calc.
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
local solver supports TSF/DSSF and LDS/TSS. Parameter Matrix describes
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

BRISTLE DIAGNOSTICS
Bristle Views shows the active local combined solver. Each element checks
its combined demand against its own release threshold before integration.
Global Bristle Views independently calculates pure-axis forces and applies
one whole-tire friction ellipse after summing. It is a rigid-brush
comparison, not a confirmed alternative engine model or a full flexible-
carcass/camber solver. In these two views blue = sticking, orange = sliding,
gray = reference. Deflection scale B3 changes the illustration only.

Bristle Debug is the common active-local dashboard. N4 selects Stepped
(default) or Interpolated. Green = sticking; red = sliding; gray = unused
reference. It shows longitudinal/lateral components, combined force,
utilization, pressure, signed forces and elastic demand with directional
release limits. The dashed limits are signed projections of the combined
release threshold, not independent pure-slip limits. The shared source
starts at row 520. Use Apply Bristles / Refresh or Validate charts as
appropriate for your edition. The final three support sheets are Model Math,
Import Library and Chart Rules (Excel) / Chart Labels (Calc).

This separate 32-bit edition uses shorter helper formulas and reduced unused
column ranges. Prefer opening only the workbook you need. Full verification
in Apache OpenOffice 4.1.16 is still required; report crashes with the app
version and exact operation. LibreOffice has its own full-resolution edition.

PARAMETER COMPARISON SHEETS
Six worksheets contain 24 editable calculated comparisons: Compare Base,
Compare Stiffness, Compare DSSF Slide, Compare DSSF Static, Compare DSSF
Force and Compare TSF. Edit the three colored values above each chart.
Legends display the parameter name and current value in your locale.
The fixed reference settings are stated on each sheet. Changing these
values does not modify Tire Setup or imported profiles.

Each comparison curve contains 176 sample points. Whole-tire comparisons use the same eight midpoint-element
rigid-brush illustration as the wiki. Coefficient speed plots use
log10(v / m/s); source data begin at row 60. Invalid scenarios are omitted.
Static Friction Curve Peak Grip = 0 selects TSF, not DSSF. Slide Peak Grip
= 0 is valid with positive Static Peak Grip. The DSSF examples require
positive At Vel, H and N; zero-value behavior is not established.
Optimal Slipangle = 0 selects LDS, not TSS. These are calculated
illustrations, not new telemetry measurements. No additional macros
are required for the comparison sheets.
