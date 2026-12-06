WRECKFEST 1 — BRUSH TIRE MODEL TOOLKIT
Public release v1.1
=====================================

An interactive spreadsheet toolkit for analyzing and visualizing the tire
physics of Wreckfest 1. The model is independently reconstructed from
telemetry and controlled experiments.

FEATURES
  Longitudinal, lateral and combined friction curves; discrete bristles;
  contact geometry, pressure distribution, effective radius; TSF/DSSF and
  LDS/TSS model branches; WLF, temperature, load sensitivity, viscosity;
  rolling resistance, moments, thermal dynamics and relaxation research.
  Binary tire and surface profile import, controls, matrix and flowchart.

CHOOSE YOUR APPLICATION
  Excel/       Desktop Microsoft Excel on Windows; .xlsm, VBA, PowerShell.
  LibreOffice/ LibreOffice Calc; .ods, native Basic/UNO.
  OpenOffice/  Apache OpenOffice Calc; .ods, native Basic/UNO, ODF 1.2.
  Wiki/        Standalone HTML articles; open index.html in your browser.

GETTING STARTED
1. Download and extract the entire package. On Windows, if you trust the
   source and Unblock appears in ZIP Properties, unblock before extraction.
2. Keep the workbook and supporting files together. Open only the workbook
   for your spreadsheet application.
3. Enable trusted macros for controls/imports. Excel VBA and Calc Basic
   are embedded; no macro installation is necessary. For Calc formula
   views, macros are not needed for normal calculation.
4. Read Guide and configure Tire Setup. Edit the input cells, use the
   operating-point/bristle controls, and inspect the physics worksheets.
5. For imports, install Node.js LTS (https://nodejs.org/). Load .vpdp and
   .vtif/.vtir files and apply the desired profile. Manual entry does not
   require Node.js. Game files are not included.

Read the application-specific readme.txt for more instructions.

MODEL SELECTION
  TSF: Static Friction Curve Peak Grip = 0; WLF and static temperature.
  DSSF: Static Friction Curve Peak Grip > 0; direct slip-speed curves.
  LDS: Optimal Slipangle = 0; Load Dependent Stiffness Curves.
  TSS: Optimal Slipangle > 0 (up to 30 degrees); Target Slip Stiffness.
  The two switches are independent. See Parameter Matrix and Model Math.

LIMITATIONS
Excel includes legacy flexible-carcass comparison views. Calc uses native
local brush views instead; chart rendering and some features differ. The
full flexible-carcass/camber solver, zero-endpoint interpolation, element
relaxation and B/D/E activation remain incompletely established. Velsq and
Induced Drag are omitted from the current reconstruction. Intentional #N/A
values can hide undefined or unused chart points.

CREDITS AND LICENSE
Original toolkit code and original documentation: MIT (LICENSE).
The bagfile reader draws on gmazy/bag-decompress (CC0 1.0), with thanks to
Cartoons and St. Jimmy. Breckfest by MaxxWyndham is credited as upstream
inspiration; LZ4 by Yann Collet is the format reference. See
THIRD_PARTY_NOTICES.md and LICENSES/ for third-party terms and credits.
This is an unofficial research/modding toolkit, not original game code.
Not affiliated with Bugbear Entertainment or THQ Nordic.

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

Use the dedicated workbook for your application. LibreOffice and Apache
OpenOffice are maintained independently. Release notes: CHANGELOG.md.

PARAMETER COMPARISON SHEETS
Six worksheets contain 24 editable calculated comparisons: Compare Base,
Compare Stiffness, Compare DSSF Slide, Compare DSSF Static, Compare DSSF
Force and Compare TSF. Edit the three colored values above each chart.
Legends display the parameter name and current value in your locale.
The fixed reference settings are stated on each sheet. Changing these
values does not modify Tire Setup or imported profiles.

Excel and LibreOffice use 351 samples per comparison curve; OpenOffice uses
176 samples and smaller helper calculations for its 32-bit limitations. Whole-tire comparisons use the same eight midpoint-element
rigid-brush illustration as the wiki. Coefficient speed plots use
log10(v / m/s); source data begin at row 60. Invalid scenarios are omitted.
Static Friction Curve Peak Grip = 0 selects TSF, not DSSF. Slide Peak Grip
= 0 is valid with positive Static Peak Grip. The DSSF examples require
positive At Vel, H and N; zero-value behavior is not established.
Optimal Slipangle = 0 selects LDS, not TSS. These are calculated
illustrations, not new telemetry measurements. No additional macros
are required for the comparison sheets.
