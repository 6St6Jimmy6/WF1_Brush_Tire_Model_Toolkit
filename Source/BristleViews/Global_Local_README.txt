BRISTLE VIEWS — LOCAL AND GLOBAL — v1.1

Bristle Views (LOCAL): active Combined Research solver, one shared sticking/sliding decision for each element. The two directions interact before integration. Reference = local static release threshold.

Global Bristle Views (GLOBAL): rigid-brush comparison shared by Excel, LibreOffice and OpenOffice. Pure longitudinal and lateral forces/states are calculated independently from the active pressure distribution and effective coefficients at the selected operating point. Sum each pure axis, then apply one global scale factor based on the pure-slip peak force ellipse (peaks evaluated at individual release events, within |slip| <= 1 and |angle| <= 45 degrees). The longitudinal and lateral graphs show pure forces before global scaling; the combined graph shows the globally scaled resultant. Its utilization uses the directional sliding reference, so it may exceed 1. If a direction carries force but has zero sliding capacity, its utilization is undefined and the utilization bar is omitted. This is a comparison model, not an additional confirmed WF1 model or a port of the flexible-carcass/camber legacy Excel solver. Combined source state means either pure axis released; it is not a shared local release decision.

Use Bristle Debug for the filled stepped/interpolated active-local dashboard. The original Excel-only legacy analytical views remain below that dashboard. No changes were made to the active model or to imported tire settings.

All six Compare pages: chart rows enlarged to give close-to-square chart frames, controls and formula data ranges retained. All Bristle Views and Compare scatter plots explicitly use straight segments.

Stepped is the default in Bristle Debug (N4). Dashed directional limits
are signed projections of the local combined release threshold.
