function hf_run_all()
%HF_RUN_ALL  Repeat the whole add-on from the stored closed-loop runs. No Simulink needed.
%   Order: tests, synthetic pairs, ride, noise, warnings, figures. Results: hf/results, hf/figures.
%   The stored runs themselves are repeated with HF_MAKE_TRACES and HF_COLLECT.
assert(hf_tests(),'a test failed, results are not computed'); hf_twins(); hf_ride(); hf_noise(); hf_warning(); hf_figures(); disp('HF ADD-ON FINISHED');
end
