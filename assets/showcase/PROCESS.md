# PLC PEAK LOAD: development and evidence

## From synthetic workload to policy comparison

| Step | Decision | Evidence |
|---|---|---|
| Parameterize workload | Keep five protected loads totaling 305 kW, and give the same flexible requests to each of the three policies. | [Technical report](../../docs/PLC_Peak_Load_Management_Technical_Report.pdf) |
| Wire command flow | Use native Ladder Logic for command edges and latching; use Structured Text for demand, diagnostics and experiments. | [Control architecture](../../docs/diagrams/control-architecture.svg) |
| Observe and diagnose | Inspect native experiment values, then examine the HMI and trace independently. The trace snapshot is a steady interval and the HMI reuses baseline data. | [Original capture catalog](../../evidence/screenshots/README.md) |
| Check the result | Read three separate instance results at a 700 kW limit; check energy delivery, pending work, and responses to controls and bad limits. | [Recorded native results](../../tests/native-runtime-results.json) |

The slideshow is an edited sequence of four genuine public screenshots. No new runtime tests, synthetic footage, plant measurements or safety claims were added.
