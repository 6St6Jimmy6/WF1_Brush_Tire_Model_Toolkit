## v1.1 — Bristle visualization, parameter comparisons and Calc improvements

### New features
- Added Local and Global Bristle Views to all three editions, with schematic elastic deflection, sticking/sliding states, per-bristle forces and friction utilization.
- Added 24 editable parameter comparison charts across six worksheets, covering base friction, pressure distribution, stiffness, load and speed sensitivity, DSSF and TSF temperature effects.
- Unified Bristle Debug around the active local solver, including stepped and interpolated displays (Stepped by default), signed pressure, actual forces, and separate longitudinal and lateral release-limit curves.

### Spreadsheet improvements
- Matched the new charts to the toolkit's dark theme, improved row heights and made comparison charts approximately square.
- Replaced generic scenario legends with dynamic parameter names and locale-aware values.
- Corrected chart data ranges, straight-line rendering, friction utilization, and current-temperature markers.
- Fixed log-quadratic static friction temperature interpolation in Tire Setup, Static Friction and Temperature Sweeps.
- Fixed stale Excel calculation-chain references and chart axis settings.
- Kept Model Math, Import Library and Chart Rules / Chart Labels as the final three worksheets.

### LibreOffice and Apache OpenOffice
- Maintained independent native Calc editions with embedded Basic/UNO controls.
- LibreOffice retains 351 samples per comparison curve and full-resolution formulas.
- Apache OpenOffice uses 176 samples per curve, shorter helper formulas, and trimmed unused column ranges to reduce 32-bit memory and formula-parser pressure.
- Improved OpenOffice compatibility by replacing unsupported formulas and fixing native chart titles and references.

### Documentation
- Added dedicated wiki articles for TSF, DSSF, LDS, TSS and Models A–D, with updated model flow and activation information.
- Added single-parameter comparison illustrations, standardized parameter names, mathematical notation, units and reference configurations.
- Updated terminology to describe telemetry recorded by an independent memory-reading program rather than built-in game telemetry.
- Updated the embedded Guides, readmes and source documentation for v1.1.

### Notes
The local combined solver remains the primary reconstructed WF1 model. The global ellipse view is a rigid-brush comparison, not another confirmed game model; Excel retains its older flexible-carcass diagnostic calculations. Apache OpenOffice has additional 32-bit optimizations and may require more application-specific testing. Use the workbook for your own spreadsheet application and keep the accompanying files together.
