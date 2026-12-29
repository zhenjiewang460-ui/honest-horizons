function exp4_train(which)
%EXP4_TRAIN  Development pipelines: train on 80 % of block A's vehicles, calibrate
%   on the other 20 %. 'plain' versus 'robust' (leader masking + noise).
cfg = hhConfig(); A = loadWindows('A',cfg); An = noisyWindows('A',0.3,cfg);
hhSeed(cfg.seed+3); v = unique(A.veh); v = v(randperm(numel(v)));
c = ismember(A.veh,v(1:round(0.2*numel(v)))); cn = ismember(An.veh,v(1:round(0.2*numel(v))));
for w = which
    f = fullfile(projectRoot(),'cache',sprintf('p4_%s_s%d.mat',w{1},1)); if exist(f,'file'), continue, end
    opt.seed = 1; opt.maskK = strcmp(w{1},'robust'); N = [];
    if opt.maskK, N = subWindows(An,~cn); end
    t = tic; P = trainPipeline(subWindows(A,~c),N,subWindows(A,c),cfg,opt); %#ok<NASGU>
    save(f,'P','-v7'); fprintf('%s %.0f s\n',w{1},toc(t));
end
end
