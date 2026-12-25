![PLC PEAK LOAD | Engineering case study](assets/showcase/cover.png)

[Watch the MP4](assets/showcase/scenario-evidence.mp4) · [View animated GIF](assets/showcase/scenario-evidence.gif) · [Read the technical report](docs/PLC_Peak_Load_Management_Technical_Report.pdf) · [Browse source screenshots](evidence/screenshots/README.md) · [Inspect validation](tests/README.md) · [Development process](assets/showcase/PROCESS.md)

[![Open the PLC PEAK LOAD demo](evidence/screenshots/19-hmi-final-60-min.webp)](assets/showcase/scenario-evidence.mp4)

This short loop uses original CODESYS screenshots. It is not a live recording; compare policy peaks using the recorded native assertions, not the repeated baseline fields on the HMI.

[Restore the native project and verify checksums](RESTORE.md)

### Evidence at a glance

- 20 virtual loads across a 60-minute scenario.
- Verified peaks: 850 / 695 / 700 kW.
- Software simulation only; no utility billing claim.

# PLC Peak Load Management

**A CODESYS simulation of industrial demand control**  
Prince Kumar · CODESYS V3.5 SP22 Patch 5 · IEC 61131-3 Structured Text + Ladder Diagram

How much peak demand can a scheduler remove without leaving flexible work unfinished? This project compares three controllers on the same **20 virtual loads**: an unconstrained baseline, a fixed-priority scheduler, and an adaptive scheduler that also considers backlog. The experiment models 60 minutes. It does not control any physical equipment.

[Native project](project/PLC_Peak_Load_Management.project) · [Technical report](docs/PLC_Peak_Load_Management_Technical_Report.pdf) · [All 19 screenshots](evidence/screenshots/README.md) · [Test cases and results](tests/README.md)

## What it does

- Separates five protected loads (305 kW total) from fifteen flexible loads. The two managed strategies admit flexible work only within the configured headroom; the baseline disregards the limit.
- Runs three independent instances of the same scenario function block against two common demand bursts. It tracks demand, peak, energy delivered, queued work, violations and the highest **non-overlapping** 15-minute block average.
- Uses native Ladder Logic for input edges and a run latch, and Structured Text for the experiment, demand model, and diagnostics. The native HMI and Trace are included in the project.

![Operator commands, scheduler, three scenarios, diagnostics and Trace](docs/diagrams/control-architecture.svg)

## Run it

1. Download the [original project](project/PLC_Peak_Load_Management.project) and open it in **CODESYS Development System V3.5 SP22 Patch 5** on Windows. Use the project’s declared CODESYS libraries and Visualization components. Do not connect to a physical PLC, gateway, or HMI runtime.
2. Build the active application. Select **Online → Simulation** and confirm the IDE indicates simulation mode **before** using **Online → Login**. Start the local simulated application with **Debug → Start (F5)**. See [CODESYS Simulation help](https://content.helpme-codesys.com/en/CODESYS%20Development%20System/_cds_cmd_simulation.html).
3. Open **VISU_EnergyManagement**. Set the next limit to **700 kW**, then press **RESET** to apply it. Use **STEP** to advance once while stopped, or **START** for the full run. **STOP** pauses advancement; **ACKNOWLEDGE** clears a latched alarm only once its cause is gone. The virtual minute advances on an eligible PLC scan, not once per wall-clock minute.
4. To compare policies, watch the three `PRG_Experiment` instances or use the separate variables in **TRACE_PeakDemand**. Start Trace recording before START to observe the full run. The supplied screenshot captures only a steady interval.

## Results and evidence

- **Fresh build:** CODESYS compiled the supplied native project copy with **0 errors and 0 warnings**. [Compiler output](tests/codesys-build.txt).
- **Original HMI capture:** **60/60** simulated minutes, configured limit **700 kW**, displayed peak **850 kW**, displayed energy **577.50 kWh**, completion **100%**, alarm code **0**. The latest project export confirms that the three HMI panels are bound to the same baseline values. The screenshot cannot establish separate policy outcomes; use the independent instance values and test notes below.
- **Reference calculation:** Protected power is 305 kW throughout. Flexible requests add 545 kW during two 15-minute bursts, so baseline demand reaches 850 kW and requested energy is 577.50 kWh. [Reproduce the reference checks](tests/reference_model.py).

### Verified values read directly from CODESYS simulation

| Scenario | Peak demand | Reduction vs baseline | Delivered energy | Pending work |
|---|---:|---:|---:|---:|
| Baseline | 850 kW | — | ≈577.50 kWh | 0 |
| Fixed priority | **695 kW** | **18.24%** | ≈577.50 kWh | 0 |
| Adaptive backlog | **700 kW** | **17.65%** | ≈577.50 kWh | 0 |

These are direct reads from the three controller instances in the same 700 kW software simulation. Fixed priority produced the lower peak in this workload; that is not a claim that it always wins. The run finished at minute 60 with energy balances passing and alarm code 0. Twelve recorded native assertions passed, including RESET, held STEP, STOP, and two bad-limit checks. See [recorded values](tests/native-runtime-results.json) and [test cases](tests/README.md).

### Native HMI and Peak Demand Trace

[![Final CODESYS HMI showing a completed 60-minute experiment](evidence/screenshots/19-hmi-final-60-min.webp)](evidence/screenshots/19-hmi-final-60-min.webp)

[![Native Peak Demand Trace, steady interval only](evidence/screenshots/18-trace-final-steady-interval.webp)](evidence/screenshots/18-trace-final-steady-interval.webp)

The [chronological gallery](evidence/screenshots/README.md) includes the original setup, Ladder edits, debug captures, earlier errors, and final evidence. The [public report](docs/PLC_Peak_Load_Management_Technical_Report.pdf) retains the historical technical write-up and adds the six previously missing captures and a native validation addendum. Report sections labeled reconstructed are historical reference material; the repository exports come directly from CODESYS.

## Source map

| Path | Contents |
|---|---|
| [project](project/) | Original native CODESYS project, byte-for-byte copy of the latest saved file |
| [source/structured-text](source/structured-text/) | Five direct Structured Text extracts |
| [source/ladder](source/ladder/) | Operator Ladder Diagram PLCopen XML with real graphical connections, plus its declaration |
| [source/exports](source/exports/) | Complete six-POU CODESYS PLCopen export (ST + LD) |
| [evidence/screenshots](evidence/screenshots/) | 19 original screenshots and checksums |
| [tests](tests/) | Test cases, recorded evidence, reference calculation and build summary |

## Limits

This is a **software-only academic simulation**. It uses synthetic loads and no physical PLC, meters, measured tariffs, or utility billing data. It does not claim global scheduling optimality, a hard cap below must-run demand, device commissioning, or industrial safety validation. A fixed 15-minute average is not a rolling billing-demand calculation. The native HMI binding issue and the limited captured Trace interval are retained and documented rather than hidden.

**License:** [MIT for original software](LICENSE); [scope and third-party rights](LICENSE-SCOPE.md).
