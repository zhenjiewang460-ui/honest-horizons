function exp2_leakage(jobSel)
%EXP2_LEAKAGE  How much apparent skill comes from the evaluation protocol?
%   Part 1 (split leakage): the TEST WINDOWS are the same in all conditions and
%   the TRAINING SET SIZE is the same; only the origin of the training windows
%   changes:
%     window  : other windows of the same vehicles are allowed in training
%     vehicle : test vehicles removed, but training covers the same minutes
%     block   : training from the previous 15-minute block (with embargo)
%   Part 2 (filter leakage): train on A, test on B, inputs smoothed with a
%   zero-phase filter of 1.1, 2.1 or 4.1 s instead of the causal filter.
%   Targets are identical in all conditions.
cfg = hhConfig(); root = projectRoot();
jobs = {};
for s = 1:3
    for p = {'window','vehicle','block'}
        for k = {'knn','ridge','gru'}
            if s>1 && ~strcmp(k{1},'gru'), continue, end
            jobs(end+1,:) = {1,p{1},k{1},s}; %#ok<AGROW>
        end
    end
    for w = [11 21 41]
        for k = {'ridge','gru'}
            if s>1 && ~strcmp(k{1},'gru'), continue, end
            jobs(end+1,:) = {2,sprintf('sg%d',w),k{1},s}; %#ok<AGROW>
        end
    end
end
if nargin<1, jobSel = 1:size(jobs,1); end
for j = jobSel(jobSel<=size(jobs,1))
    [part,cond,kind,seed] = jobs{j,:};
    f = fullfile(root,'cache',sprintf('e2_p%d_%s_%s_s%d.mat',part,cond,kind,seed));
    if exist(f,'file'), continue, end
    t = tic;
    if part==1
        B = loadWindows('B',cfg); [tr,te] = auditSplit(B,cfg);
        Te = subWindows(B,te);
        switch cond
            case 'window',  Tr = subWindows(B,tr.window);
            case 'vehicle', Tr = subWindows(B,tr.vehicle);
            case 'block',   A = loadWindows('A',cfg); hhSeed(cfg.seed+5);
                            q = randperm(numel(A.veh)); Tr = subWindows(A,sort(q(1:numel(tr.window)))');
        end
    else
        w = str2double(cond(3:end));
        Tr = leakyWindows('A',w,cfg); Te = leakyWindows('B',w,cfg);
    end
    M = fitModel(kind,Tr,cfg,cfg.K,seed); P = applyModel(M,Te,cfg);
    E.lon = single(P-Te.Y); E.veh = Te.veh; E.t0 = Te.t0; E.nTrain = numel(Tr.veh); %#ok<STRNU>
    save(f,'-struct','E','-v7');
    fprintf('part %d %-8s %-6s s%d n=%d %s (%.0f s)\n',part,cond,kind,seed,numel(Tr.veh),sprintf('%6.2f',scoreRmse(P,Te.Y,cfg)),toc(t));
end
end

