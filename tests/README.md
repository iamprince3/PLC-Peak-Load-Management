# Verification

The three evidence sources answer different questions: the **CODESYS build** checks the native project compiles; the **native runtime** can test the controller values directly; the historical **HMI and Trace screenshots** show what was visible on screen. The standalone Python reference checks the arithmetic and policy logic independently. It does not run the PLC.

## Reproduce

- Start with the published `project/PLC_Peak_Load_Management.project` and follow the root README in local simulation mode only.
- Use `PRG_Experiment.Baseline`, `Priority`, and `Adaptive` in the Watch window; do not use the duplicate HMI panels for separate results.
- Run `python tests/reference_model.py -v` from the repository root. The reference has no non-standard dependencies. All **three** checks passed at publication.

| Test case | Expected |
|---|---|
| RESET | Minute = 0; finished clears; the next limit becomes active. |
| Hold STEP while stopped | Exactly one virtual minute advances; releasing the button does not advance it. |
| START at 700 kW | Reaches minute 60 and flags completion; no diagnostic alarm in the nominal run. |
| Baseline at 700 kW | 850 kW peak, about 577.50 kWh delivered, 30 minutes over limit. |
| Managed policies at 700 kW | Peak no higher than 700 kW, no flexible backlog at the end. |
| STOP | The virtual minute holds, then advances only after START or a valid STEP. |
| Reset with a zero limit | Configuration fault (alarm 10); START must not advance the clock. |
| 250 kW limit | Less than the 305 kW protected load; managed policies flag infeasibility (alarm 20), not a guarantee of staying below the requested limit. |
| Meter fault and all alarm classes | Not covered by the nominal run. Requires a dedicated fault-injection test. |
| Native Trace | Historical final image shows a steady interval only. No full native Trace recording is claimed from this screenshot. |

## Independent 700 kW reference

| Scenario | Instantaneous peak | Peak 15-minute block | Energy delivered | Minutes over limit |
|---|---:|---:|---:|---:|
| Baseline | 850 kW | 850.00 kW | 577.50 kWh | 30 |
| Fixed priority | 695 kW | 695.00 kW | 577.50 kWh | 0 |
| Adaptive | 700 kW | 696.67 kW | 577.50 kWh | 0 |

All three reference cases finish without flexible backlog. The model checks energy conservation on each simulated minute using exact arithmetic. Depending on rounding, the native PLC's REAL values may differ slightly.

## Native verification

[Fresh compiler messages](codesys-build.txt).

The published project ran in local CODESYS simulation with the device's simulation mode verified before login. **12/12 recorded assertions passed** (including repeated RESET checks). The [machine-readable results](native-runtime-results.json) retain the raw CODESYS REAL readings. Some completion values are slightly above 100% because of floating-point accumulation; pending work was zero for both managed policies and all energy balance flags passed.

The [native readout CSV](native-demand-samples.csv) has a sparse subset of minutes observed during the run; it is not a complete trace or continuous time series. The [full list of screenshots](../evidence/screenshots/README.md) shows the native Trace and HMI separately.

