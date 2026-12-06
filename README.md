# Wreckfest 1 — Brush Tire Model Toolkit

![Release](https://img.shields.io/badge/release-v1.1-1768ac) [![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE) ![Platform](https://img.shields.io/badge/spreadsheets-Excel%20%7C%20LibreOffice%20%7C%20OpenOffice-40566b)

An interactive spreadsheet toolkit for exploring, analyzing and visualizing the tire physics of Wreckfest 1. The mathematical model is independently reconstructed from telemetry and controlled experiments. Telemetry was recorded with an independent memory-reading program. Change tire parameters, load your own game files, and examine their effects without repeatedly testing every parameter change in-game.

![Contact patch schematic](Images/Brush-contact-patch.png)

*Discrete brush elements in the contact patch. The diagrams and computed examples in this repository illustrate the reconstructed model, not original game source code.*

## Features

- Longitudinal, lateral and combined friction curves, discrete bristle release and combined-slip force maps.
- Contact geometry, loaded/effective radius, pressure distribution and individual bristle behavior.
- Temperature Shifter Friction (TSF) and Direct Slip Speed Friction (DSSF).
- Load Dependent Stiffness Curves (LDS), Target Slip Stiffness (TSS), WLF, static-temperature effects, load sensitivity and viscosity.
- Rolling resistance, tire moments, thermal dynamics and relaxation research.
- Imports for WF1 `.vpdp`, `.vtif` and `.vtir` files; selectable surface profiles and native operating-point controls.
- A parameter activation matrix, model flowchart, equations and detailed physics articles.

### Discrete-bristle friction

![Example calculated longitudinal friction curves](Images/Longitudinal-friction.png)

*Example calculated curves for different static friction coefficients. Stepped transitions represent individual bristle release.*

<details>
<summary>Direct Slip Speed Friction example</summary>

![Direct Slip Speed Friction curves](Images/Direct-slip-speed-friction.png)

Example calculations and coefficients inferred from telemetry under the direct slip-speed branch.

</details>

### Model selection

The friction and stiffness selections are independent. The four combinations share the active local brush solver.

| Friction law | Selector | Stiffness law | Selector |
| --- | --- | --- | --- |
| TSF | Static Friction Curve Peak Grip = 0 | LDS | Optimal Slipangle = 0 |
| DSSF | Static Friction Curve Peak Grip > 0 | TSS | Optimal Slipangle > 0 (up to 30°) |

![Model flowchart](WF1_Model_Flow.svg)

The flowchart describes reconstructed model dependencies, not the game's exact internal execution order. See [Parameter Activation Matrix](WF1_Parameter_Activation_Matrix.html) and the [physics documentation](Wiki/index.html) for the conditions and limitations of each law.

## Choose your spreadsheet application

| Application | Workbook | Controls |
| --- | --- | --- |
| Microsoft Excel (desktop, Windows) | [Excel](Excel/) — `WF1 Tire Model.xlsm` | Embedded VBA and Windows PowerShell |
| LibreOffice Calc | [LibreOffice](LibreOffice/) — `WF1 Tire Model.ods` | Embedded Basic/UNO |
| Apache OpenOffice Calc | [OpenOffice](OpenOffice/) — `WF1 Tire Model.ods` | Embedded Basic/UNO, ODF 1.2 |

Excel provides the legacy flexible-carcass diagnostic comparisons in addition to the active local solver. The Calc editions use native formula-based diagnostic views; they are not complete ports of those legacy VBA calculations. The active local Combined Sweep and Momentum calculations use shared model logic. Chart appearance can vary by application. LibreOffice and Apache OpenOffice are maintained as separate native editions; the latter includes targeted 32-bit optimizations.

## Getting started

1. Download the complete release ZIP from the repository's Releases section (or download the repository as a ZIP).
2. If you trust the download, on Windows use **Properties → Unblock** on the ZIP if that option is present, then extract the entire package. Keep each workbook and its accompanying scripts together.
3. Open the workbook from the folder for your spreadsheet application. Do not open the Excel workbook in Calc as a substitute for the native ODS edition.
4. Allow document macros only if you trust the package and need the controls or file-import functions. Excel's VBA is embedded; no module installation or VBA project access setting is required for ordinary use.
5. Start with **Guide**, then **Tire Setup**. Change the editable input cells or import a tire and surface profile. Apply the operating point/bristle count as applicable, and inspect the calculation pages.

**Excel:** use `WF1 Controls.cmd` or the workbook's Controls button for the Windows control panel. See [Excel readme](Excel/readme.txt) and the [Windows unblock illustration](Excel/Windows%20Unblock.png).

**Calc:** use the **Native Controls** worksheet. Formula calculations do not require macros; use `F9` to recalculate or `Ctrl+Shift+F9` for a full recalculation. See the [LibreOffice readme](LibreOffice/readme.txt) or [OpenOffice readme](OpenOffice/readme.txt).

### Import game files

Install [Node.js LTS](https://nodejs.org/) for binary imports (not needed for manual parameter entry). Use the import controls to load a `.vpdp` surface file and a `.vtif` or `.vtir` tire file. Select the intended surface/profile and apply it explicitly. The front and rear tire imports populate their respective axle data. The workbook is the source of truth for the selected parameters.

The toolkit targets supported WF1 binary formats, not every possible revision or game file. The game files themselves are not supplied.

## Documentation

Open [Wiki/index.html](Wiki/index.html) locally in a web browser after extracting the package. The HTML articles contain embedded figures and mathematics and work without a network connection. GitHub's file viewer may display HTML source rather than render the pages.

| Article | Contents |
| --- | --- |
| [WF1 Brush Tire Model](Wiki/WF1_tire-physics.html) | Overall model, geometry, brush mechanics, force and moment calculations |
| [.vpdp — Vehicle Physics Tire Dynamics Profiles](Wiki/WF1_vpdp.html) | Friction, temperature, stiffness, load sensitivity and profile parameters |
| [.vtif — Vehicle Part Tires Front](Wiki/WF1_vtif.html) | Front tire properties and file structure |
| [.vtir — Vehicle Part Tires Rear](Wiki/WF1_vtir.html) | Rear tire properties and file structure |
| [Parameter Activation Matrix](Wiki/WF1_matrix.html) | Conditions that enable, bypass or replace parts of the model |

### Model articles

- [Temperature Shifter Friction (TSF)](Wiki/WF1_TSF.html)
- [Direct Slip Speed Friction (DSSF)](Wiki/WF1_DSSF.html)
- [Load Dependent Stiffness Curves (LDS)](Wiki/WF1_LDS.html)
- [Target Slip Stiffness (TSS)](Wiki/WF1_TSS.html)
- [Model A](Wiki/WF1_Model_A.html)
- [Model B](Wiki/WF1_Model_B.html)
- [Model C](Wiki/WF1_Model_C.html)
- [Model D](Wiki/WF1_Model_D.html)

### Bristle diagnostics

**Bristle Views (local)** shows the active solver: each element checks its combined longitudinal and lateral demand against its own release threshold before integration. **Global Bristle Views** calculates independent pure-axis forces and applies a whole-tire ellipse after integration. The global view is a rigid-brush comparison, not a second confirmed WF1 solver. Both use straight-line geometry; blue = sticking, orange = sliding, gray = reference. Deflection scale B3 changes only the illustration.

**Bristle Debug** is the shared active-local dashboard. Select Stepped (default) or Interpolated in N4. Green = sticking, red = sliding, gray = unused reference. Separate signed longitudinal/lateral release-limit projections are shown alongside elastic demands. Excel retains its legacy flexible-carcass comparisons separately.

![Active bristle view preview](Images/WF1_Active_Bristle_View.png)

### Parameter comparisons

The six Compare worksheets contain 24 dynamic, approximately square dark-theme charts matching the wiki's single-parameter examples. Edit the three colored values above each panel; legends show parameter names and localized values. Tire Setup remains independent. Excel and LibreOffice use 351 samples per curve; OpenOffice uses 176 with shorter helper formulas and smaller unused ranges for 32-bit compatibility. Invalid scenarios are omitted (e.g. zero Static Peak Grip in DSSF or zero Optimal Slipangle in TSS). Zero Slide Peak Grip is valid when DSSF is active.

Keep Model Math, Import Library and Chart Rules (Excel) / Chart Labels (Calc) last, in that order. See [v1.1 release notes](CHANGELOG.md).

## Research scope and limitations

Many relationships are supported by controlled telemetry, but this is a reconstruction rather than a copy of the engine. Full flexible-carcass and camber coupling, zero-grip endpoint interpolation, element relaxation and conditional effective-radius B/D/E behavior are not completely established. Velsq and Induced Drag are omitted from the reconstructed equations because their effects were not detected in the tested paths. The Guide, Parameter Matrix and Model Math sheets distinguish active calculations from reference comparisons and provisional equations. Intentional `#N/A` values can suppress undefined or unused chart points.

## Contributing and reporting issues

Bug reports, telemetry measurements, parameter documentation and mathematical corrections are welcome. Include the spreadsheet application and its version, the relevant worksheet or control, input parameters, expected and actual output, and a minimal reproduction if possible. Avoid uploading copyrighted game files or private telemetry unless you have permission to share them.

Readable VBA source from the Excel workbook is available in [Source/VBA](Source/VBA/). Native Basic source and JavaScript/PowerShell files are provided alongside the respective workbooks. Use the embedded macros for normal operation. See [Source/README.md](Source/README.md) for source organization.

## Credits and license

Thanks to the Wreckfest modding community for its file-format and physics research, especially [bag-decompress](https://github.com/gmazy/bag-decompress) (CC0 1.0), Cartoons and St. Jimmy. [Breckfest](https://github.com/MaxxWyndham/Breckfest) by MaxxWyndham is credited as upstream inspiration, and [LZ4](https://github.com/lz4/lz4) by Yann Collet provides the compression format reference.

Original toolkit code and original documentation are released under the [MIT License](LICENSE), subject to the applicable rights and third-party terms described in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

This is an unofficial community research and modding toolkit. It is not affiliated with or endorsed by Bugbear Entertainment or THQ Nordic. Wreckfest and its related intellectual property belong to their respective owners.
