%RUN_ALL  Reproduce every table and figure from the compact data in data/processed.
%   Results are cached in cache/; delete that folder to start from zero.
startup_hh; run_tests;
exp1_benchmark; exp2_leakage; summarizeDev;     % round 1: benchmark, leakage audit
exp3_style; exp4_train({'plain','robust'});     % round 2: style, robust pipeline
final_train; final_evaluate(); make_figures;     % round 3: frozen model, locked test
for n = {'C2','I1','I2','I3'}, final_evaluate(n{1}); end      % unseen minutes and another highway
final_external; externalLoopTable; make_transfer_figures;
