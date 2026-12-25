# Restore PLC Peak Load Management from GitHub

The complete saved native CODESYS project is present in this public repository.
No CODESYS installation, vendor library binaries or licensing material are
distributed here. A `.projectarchive` is not currently supplied; the original
editable `.project` is the recovery file, and an archive restore has not been
tested. Keep a copy of the recovered file before making changes.

## Download and check the files

Use a new directory on your Windows PC. Do not overwrite an existing working
copy if it contains changes.

```powershell
git clone https://github.com/iamprince3/PLC-Peak-Load-Management.git
Set-Location PLC-Peak-Load-Management
Get-FileHash -Algorithm SHA256 'project/PLC_Peak_Load_Management.project'
Get-FileHash -Algorithm SHA256 'docs/PLC_Peak_Load_Management_Technical_Report.pdf'
```

Alternatively, use GitHub's **Code > Download ZIP** and extract the source before
opening the project. Verify the same two checksums in the extracted folder.
Do not use them to validate any locally modified copy.

| Artifact | SHA-256 |
| --- | --- |
| [PLC_Peak_Load_Management.project](project/PLC_Peak_Load_Management.project) | `2ab14f52d8c0e2dbc9760648e1bb610dc86c1f9126a428eecb2d0cffcd9a9d34` |
| [PLC_Peak_Load_Management_Technical_Report.pdf](docs/PLC_Peak_Load_Management_Technical_Report.pdf) | `9b26fcee045988b14a974e5a5ba8d30c26aedc256bb5f4c7162f2848addca16c` |

## Open and test in simulation only

The original local native project, PDF report and all 19 source screenshots
matched the checked-out public repository byte for byte on 2026-12-25. Source
exports, native test records and the reference code matched (allowing Windows
CRLF line endings where applicable). The original local README is older
than the public showcase README and was not substituted.

1. Open the writable project copy in CODESYS Development System V3.5 SP22
   Patch 5 (3.5.22.50), with the compatible device, standard library and
   visualization packages installed. The editable native .project contains
   the original application, native HMI and trace. The PLCopen XML and ST
   exports under [source](source/) are supplementary, not replacements for
   the complete native project.
2. Select the application and build offline. The retained [compiler log](tests/codesys-build.txt)
   records 0 errors and 0 warnings. No new native build was performed in this
   repository audit.
3. Select Online > Simulation and confirm the virtual device before any login.
   Never select a physical gateway/device. Use Online > Login and Debug >
   Start only with the isolated software simulation.
4. Open VISU_EnergyManagement. Set the next limit to 700 kW, apply RESET,
   then START. Observe the independent Baseline, Priority and Adaptive
   instances of PRG_Experiment rather than the duplicated baseline HMI
   panels. The original run reached 60 simulated minutes; peaks were 850,
   695 and 700 kW respectively. Consult the recorded [native cases](tests/README.md)
   and [readouts](tests/native-runtime-results.json); 12/12 assertions were
   recorded passing in the earlier run.
5. The independent arithmetic/reference test can be run from the clone with
   `python tests/reference_model.py -v`. It is not a native PLC test.
6. Native trace and the original screenshot gallery can be inspected using
   [the evidence index](evidence/screenshots/README.md). The HMI binding issue
   and partial native Trace capture remain documented; the repository does
   not claim a complete trace, physical equipment test or complete fault test.

## Verification boundary and license

Repository audit verified the checked-out GitHub native project bytes and
artifacts. No new CODESYS runtime or archive-restoration test was performed.
The original project and previous evidence are unchanged. CODESYS libraries,
device definitions, matching visualization packages and runtime are separate
prerequisites and must be obtained from authorized sources. This repository
is a software-only academic project, not a deployment or safety validation.

[MIT License](LICENSE) applies to original software; see
[scope and third-party rights](LICENSE-SCOPE.md).
