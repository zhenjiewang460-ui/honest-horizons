# Acceptance run: ACCEPTED

MATLAB R2026b, 2026-12-29 01:50:50. 9 passed, 0 failed, 1 not run.

| ID | Check | Expected | Status | s | Note |
|---|---|---|---|---|---|
| T0 | Environment | release and products listed | **PASS** | 1 |  |
| T1 | Syntax check of all files | 0 errors | **PASS** | 2 |  |
| T2 | Unit tests | 12 lines PASS | **PASS** | 3 |  |
| T3 | Edge cases and future scrambling | "edge cases PASSED" | **PASS** | 1 |  |
| T4 | Closed loop against stored V1 numbers | 24 runs, below 1e-6 | **PASS** | 3 |  |
| T5 | One-minute demo | three "ok", 5 s errors within 0.05 m | **PASS** | 10 |  |
| T6 | Locked test repeated from frozen weights | GRU 3.373 m at 5 s, all within 0.01 m | **PASS** | 5 |  |
| T7 | Simulink model: build, compile, 24 runs, negative control | deviation below 1e-6, control must deviate | **PASS** | 35 |  |
| T8 | Network against gruLayer | one convention below 1e-4 | **PASS** | 1 |  |
| T9 | LSTM trained with the toolbox | 5 s error on block B below 4.5 m | **NOT RUN** | 0 | only with tum_acceptance('full'), Deep Learning Toolbox and blocks A, B from the V1 package |
