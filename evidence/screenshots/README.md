# Original CODESYS evidence

Nineteen supplied full-resolution captures in development order. Intermediate compiler errors and unfinished screens are retained as development history. Figures 18 and 19 show a steady Trace interval and the final supplied HMI respectively.

| # | Original image | What it shows |
|---|---|---|
| 01 | [01-project-created.webp](./01-project-created.webp) | CODESYS project and virtual target created. |
| 02 | [02-initial-demand-watch.webp](./02-initial-demand-watch.webp) | Initial instantaneous meter calculation and over-limit flag. |
| 03 | [03-meter-validation.webp](./03-meter-validation.webp) | Expanded meter watch and validity state in simulation. |
| 04 | [04-scenario-inspection.webp](./04-scenario-inspection.webp) | Developing scenario backlog and energy bookkeeping. |
| 05 | [05-ladder-edge-start.webp](./05-ladder-edge-start.webp) | First Ladder Logic rising-edge rung under construction. |
| 06 | [06-ladder-seal-in-draft.webp](./06-ladder-seal-in-draft.webp) | Draft START and STEP edges and unfinished seal-in network. |
| 07 | [07-command-wiring-errors.webp](./07-command-wiring-errors.webp) | Earlier compiler diagnostics during command integration; not the release build. |
| 08 | [08-hmi-control-strip.webp](./08-hmi-control-strip.webp) | Early native HMI button layout. |
| 09 | [09-hmi-editor-diagnostics.webp](./09-hmi-editor-diagnostics.webp) | Earlier HMI layout and build troubleshooting. |
| 10 | [10-trace-configuration.webp](./10-trace-configuration.webp) | Native TRACE_PeakDemand setup dialog. |
| 11 | [11-hmi-minute-zero.webp](./11-hmi-minute-zero.webp) | Native HMI at minute 0 with zero scenario results. |
| 12 | [12-trace-idle.webp](./12-trace-idle.webp) | Early native Trace capture before the experiment; simulated limit line visible. |
| 13 | [13-hmi-start-troubleshooting.webp](./13-hmi-start-troubleshooting.webp) | Native HMI at minute 0 while troubleshooting START. |
| 14 | [14-ladder-offline-networks.webp](./14-ladder-offline-networks.webp) | Three visible operator networks in the offline Ladder editor. |
| 15 | [15-ladder-online-seal-in.webp](./15-ladder-online-seal-in.webp) | Online Ladder Logic with the run command and contacts visible. |
| 16 | [16-hmi-earlier-final.webp](./16-hmi-earlier-final.webp) | Earlier run reached minute 60, showing 563.33 kWh and repeated panel results. |
| 17 | [17-experiment-watch.webp](./17-experiment-watch.webp) | Earlier scheduler watch with finished and balance flags; historical debug evidence. |
| 18 | [18-trace-final-steady-interval.webp](./18-trace-final-steady-interval.webp) | Native Trace of a steady interval; it does not contain a complete 60-minute transient. |
| 19 | [19-hmi-final-60-min.webp](./19-hmi-final-60-min.webp) | Final supplied native HMI: 60/60, 700 kW limit, 850 kW displayed peak, 577.50 kWh, 100% displayed completion, alarm code 0. The displayed scenario values match; this is not separate proof for all three scenarios. |
