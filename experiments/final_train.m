function final_train(jobs)
%FINAL_TRAIN  Train the frozen configuration: fit on A, calibrate on B.
%   Jobs 1-3: robust pipeline, seeds 1-3 (seed 1 is exported to Simulink).
%   Jobs 4-6: GRU with zero-phase (2.1 s) inputs, for the filter-leakage test.
%   Nothing in this function reads block C or I-80.
cfg = hhConfig(); root = projectRoot(); if nargin<1, jobs = 1:6; end
A = loadWindows('A',cfg);
for j = jobs
    if j<=3
        f = fullfile(root,'cache',sprintf('final_s%d.mat',j)); if exist(f,'file'), continue, end
        opt.seed = j; opt.maskK = true; t = tic;
        P = trainPipeline(A,noisyWindows('A',0.3,cfg),loadWindows('B',cfg),cfg,opt); save(f,'P','-v7');
        fprintf('final pipeline seed %d (%.0f s)\n',j,toc(t));
        if j==1
            save(fullfile(root,'models','hh_pipeline.mat'),'P','-v7');
            P = exportPredictor(P,cfg); save(fullfile(root,'models','hh_predictor.mat'),'P','-v7');
        end
    else
        f = fullfile(root,'cache',sprintf('final_leaky_s%d.mat',j-3)); if exist(f,'file'), continue, end
        M = fitModel('gru',leakyWindows('A',21,cfg),cfg,4,j-3); save(f,'M','-v7'); fprintf('leaky seed %d\n',j-3);
    end
end
end
