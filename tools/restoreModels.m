function restoreModels()
%RESTOREMODELS  Copy the frozen models to cache/ to repeat the locked test only.
%   restoreModels; final_evaluate('C')     repeats the test without any training
%   run_all                                trains everything again
root = projectRoot(); c = fullfile(root,'cache'); if ~exist(c,'dir'), mkdir(c); end
copyfile(fullfile(root,'models','frozen','*.mat'),c); fprintf('frozen models copied to cache/\n');
end
