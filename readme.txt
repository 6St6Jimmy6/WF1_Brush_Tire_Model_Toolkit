WRECKFEST 1 — BRUSH TIRE MODEL TOOLKIT
Public release v1.0
=====================================

An interactive spreadsheet toolkit for analyzing and visualizing the tire
physics of Wreckfest 1. The model is independently reconstructed from
in-game telemetry and controlled experiments.

FEATURES
  Longitudinal, lateral and combined friction curves; discrete bristles;
  contact geometry, pressure distribution, effective radius; TSF/DSF and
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
  DSF: Static Friction Curve Peak Grip > 0; direct slip-speed curves.
  LDS: Optimal Slipangle = 0; load-dependent stiffness curves.
  TSS: Optimal Slipangle > 0 (up to 30 degrees); target-slip stiffness.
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
