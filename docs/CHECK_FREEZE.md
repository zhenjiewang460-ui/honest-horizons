# How to check the freeze

`protocol_freeze.sha256` lists a hash of every file in `src/`, `simulink/` and
`experiments/`, of the protocol and of the three final models, taken before block C was
scored. From the repository root (Linux, macOS, Git Bash):

    grep -E '^[0-9a-f]{64}' docs/protocol_freeze.sha256 | sha256sum -c --quiet

Files that were edited later are reported as `FAILED`. The list below names all of them and
says why. The model files are in `cache/`, which is not part of the repository, so they are
reported as missing.

Changed after the freeze:

| File | Change | Effect on the frozen results |
|------|--------|------------------------------|
| `experiments/make_figures.m`, `src/plot/figDots.m` | layout of figures | none |
| `experiments/blockLimits.m`, `siteOf.m`, `final_evaluate.m`, `final_loop.m` | new blocks C2 and I1-I3; extra controller condition for them | none: the lines for block C are unchanged |
| `docs/PROTOCOL.md` | addendum at the end; the text above it is unchanged | none |
| `simulink/hhStepController.m`, `simulink/accParameters.m` | separate gains while no forecast exists, found after H5 failed | none: the switch is off for the frozen conditions. The exploratory run repeats the frozen condition and gives identical numbers (`results/posthoc_C.csv`, first row) |

Files added after the freeze (not in the list): `experiments/posthoc_fallback.m`,
`experiments/checkMirror.m`, `experiments/externalLoopTable.m`,
`experiments/final_external.m`, `experiments/make_transfer_figures.m`,
`src/convertPortal.m`, `src/plot/keyRow.m`.

## Changes in V2

The hashes describe V1. In V2 these frozen files report `FAILED`, for the reasons given:

| File | Change | Effect on the frozen results |
|------|--------|------------------------------|
| `src/hhConfig.m` | version number | none |
| `experiments/loopVehicles.m` | reads the list of cars instead of drawing them | none: same cars, compared with the stored results |
| `experiments/loadWindows.m` | comment | none |
| `simulink/hhStepEstimator.m` | values that are not finite count as drop-out | none: the recordings contain no such values |
| `simulink/hhStepController.m`, `accParameters.m`, `simulateReference.m` | guard, off for the conditions of V1 | none: 24 runs agree with stored V1 output (`tests/goldenLoop.m`) |
| `simulink/build_hh_model.m`, `scenarioSignals.m`, `run_simulink.m` | repairs for real Simulink | none: not used for the published numbers |

`docs/protocol_v2.sha256` holds the hashes and times of the V2 protocol and of its additions.

## Second freeze, for C2 and I-80

`protocol_addendum_freeze.sha256` was written after the addendum and before C2 and I-80 were
scored. It includes the frozen models. In V1 every line passes. In V2 the files named in the table above fail:

    sha256sum -c --quiet docs/protocol_addendum_freeze.sha256
