WF1 BRUSH TIRE MODEL — MICROSOFT EXCEL
Public release v1.0
=====================================

GET STARTED
1. If you trust the ZIP, use Properties > Unblock (if present) before
   extraction. See Windows Unblock.png. Extract the complete folder.
2. Open WF1 Tire Model.xlsm in desktop Excel on Windows and allow trusted
   macros. VBA is embedded. No .bas installation or VBA project access
   setting is required for normal use.
3. Start on Guide and Tire Setup. Edit amber input cells; grey cells are
   calculated. Use WF1 Controls.cmd or the workbook's Controls button.
4. Apply the operating point and bristle count as needed. Validate charts
   after changes. Keep the workbook filename and all scripts unchanged.
5. Install Node.js LTS only if you need binary imports. Import .vpdp and
   .vtif/.vtir using the controls or CMD launchers. Select a surface/profile
   and Apply selected profile. Tire Setup is the source of truth.

MODEL SELECTION
See Parameter Matrix. TSF (Static Friction Curve Peak Grip = 0) uses WLF
for sliding grip and the static temperature multiplier for static grip.
DSF (>0) evaluates distinct slip-speed curves and bypasses WLF, static
friction temperature and Speed Sensitivity; directional load scaling
uses Gx squared and Gy. Thermal dynamics remain available in both.
LDS (Optimal Slipangle = 0) uses the tread stiffness curves; TSS (>0, up to
30 degrees) replaces both tread curves. Gain K (-10 to +10) is signed;
its algebraic target is angle + gain * Fz/1000. The game behavior outside
the supported adjusted-target domain is unresolved.

WORKSHEETS
Guide, Tire Setup, Parameter Matrix; Effective Radius, Target-slip
Stiffness, Load Sensitivity; WLF, Static Friction, Speed & Friction Curves,
Temperature Sweeps, Viscosity; Combined Research, Friction, Combined
Sweep, Bristle Debug; Rolling Resistance, Momentum, Thermal Model,
Relaxation; Model Math, Import Library and Chart Rules.

Combined Research and Combined Sweep use the active local anisotropic
brush solver (17 slip-angle and 17 slip-ratio traces). Friction and
Bristle Debug include legacy VBA comparison views. Temperature Sweeps is
TSF-only reference with the selected stiffness; WLF and Static Friction
reference curves remain visible even if DSF bypasses them. Momentum uses
local-bristle sweeps and the signed rolling-resistance model. The pressure
centre estimate is a separate legacy candidate, not an added rolling term.

CALCULATION AND CHARTS
Use automatic calculation. F9 recalculates; Ctrl+Alt+Shift+F9 rebuilds
formula dependencies. If charts do not update, enable trusted macros,
recalculate, then use Validate charts. Chart Rules manages protected
chart styles. Keep extracted scripts and workbook together. Node.js is
required only for binary imports. Do not disable system-wide security
settings to run macros or scripts. If blocked by policy, review the
local trust settings or consult the system administrator.

SCOPE
Model Math explains equations and limitations. The local rigid-brush
solver does not reproduce all flexible-carcass/camber effects. The
zero-grip interior law, relaxation and B/D/E activation remain research
candidates. Velsq and Induced Drag are omitted. See ../Wiki/index.html,
../LICENSE and ../THIRD_PARTY_NOTICES.md.
