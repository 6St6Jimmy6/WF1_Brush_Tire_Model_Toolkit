# Bristle views — v1.1

`view-spec.json` documents the original local-view design; the current embedded workbook formulas and chart references are authoritative. See `Global_Local_README.txt` for both diagnostic methods. The new tab uses the existing active `Combined Research` table (rows 74–137). Excel uses native worksheet formulas and scatter charts; both Calc editions use native ODF formulas and chart objects, with no new VBA or Basic dependency.

The side-view tip offset is actual longitudinal element force divided by the strip stiffness `kx * L / N`, in mm, multiplied by the display scale. It is an illustrative elastic deflection, not a reconstruction of actual rubber dimensions or carcass bending. The colored bars are XY line strokes with the true element centers as their x positions, so they do not depend on a fixed categorical bristle count. Gray is the local release reference (or actual force if greater); it is not an extra force. Directional bar panels use combined-state longitudinal and lateral components, not independent pure-axis sweeps.

The existing solver formulas, macros, and legacy charts were preserved. LibreOffice was opened and recalculated with macros disabled: eight active bristles returned three sticking and five sliding; 16 returned six sticking and ten sliding. The five native scatter charts and their formula references loaded successfully. The Excel file was checked structurally and the original VBA binary was retained byte-for-byte; desktop Excel and Apache OpenOffice were not available for application-level visual testing.


**Worksheet ordering invariant:** Insert new visible sheets before the three final support sheets. Keep `Model Math`, `Import Library`, and `Chart Rules` (Excel) / `Chart Labels` (Calc) last, in that exact order. Preserve existing sheet identities and references.

Directional release limits on Bristle Debug: the dashed longitudinal and lateral curves are signed projections of the active local combined release threshold. For elastic demand components Dx and Dy, R = existing combined release magnitude and D = SQRT(Dx^2 + Dy^2), the projections are Rx = R*Dx/D and Ry = R*Dy/D (zero for zero demand). They are not independent pure-slip limits; the combined release decision is unchanged.

LibreOffice retains 351 comparison samples and its original full-resolution native comparison formulas. Apache OpenOffice retains 176 samples and small helper calculations for 32-bit compatibility. Static Friction marker ranges use identical current-point coordinates throughout, avoiding artificial origin points in Calc.
