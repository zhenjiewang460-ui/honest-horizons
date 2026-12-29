# Acceptance run: INCOMPLETE

Octave 8.4.0, 2026-12-28 23:19:00. 6 passed, 0 failed, 4 not run.

| ID | Check | Expected | Status | s | Note |
|---|---|---|---|---|---|
| T0 | Environment | release and products listed | **PASS** | 0 |  |
| T1 | Syntax check of all files | 0 errors | **NOT RUN** | 0 | needs MATLAB |
| T2 | Unit tests | 12 lines PASS | **PASS** | 11 |  |
| T3 | Edge cases and future scrambling | "edge cases PASSED" | **PASS** | 16 |  |
| T4 | Closed loop against stored V1 numbers | 24 runs, below 1e-6 | **PASS** | 50 |  |
| T5 | One-minute demo | three "ok", 5 s errors within 0.05 m | **PASS** | 6 |  |
| T6 | Locked test repeated from frozen weights | GRU 3.373 m at 5 s, all within 0.01 m | **PASS** | 11 |  |
| T7 | Simulink model: build, compile, 24 runs, negative control | deviation below 1e-6, control must deviate | **NOT RUN** | 0 | needs MATLAB with Simulink |
| T8 | Network against gruLayer | one convention below 1e-4 | **NOT RUN** | 0 | needs MATLAB with Deep Learning Toolbox |
| T9 | LSTM trained with the toolbox | 5 s error on block B below 4.5 m | **NOT RUN** | 0 | only with tum_acceptance('full'), Deep Learning Toolbox and blocks A, B from the V1 package |
