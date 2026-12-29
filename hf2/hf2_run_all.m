function hf2_run_all()
%HF2_RUN_ALL  Tests, invented pairs, counterexamples, stored rides, all combinations, warnings, figures.
%   Uses the stored runs of V2.4-HF and hf2/data. No Simulink, no toolbox. Results: hf2/results.
assert(hf2_tests(),'a test failed, results are not computed'); hf2_pairs(); hf2_limits(); O = hf2_ride(); hf2_sensitivity();
W = hf2_warning(); N = hf2_need(); hf2_verdicts(O,W,N); hf2_figures(); hf2_author_check(); disp('HF2 ADD-ON FINISHED');
end
