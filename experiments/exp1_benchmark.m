function exp1_benchmark(jobSel)
%EXP1_BENCHMARK  Train on block A, evaluate on development block B.
%   EXP1_BENCHMARK runs all jobs; EXP1_BENCHMARK(J) runs a subset so that
%   several processes can share the work.
cfg = hhConfig(); A = loadWindows('A',cfg); B = loadWindows('B',cfg);
jobs = {'cv',0,1;'ca',0,1;'idm',4,1;'wave',1,1;'wave',2,1;'wave',3,1;'wave',4,1;'knn',4,1;
        'ridge',0,1;'ridge',1,1;'ridge',2,1;'ridge',3,1;'ridge',4,1};
for s = 1:3, for K = 0:4, jobs(end+1,:) = {'gru',K,s}; end, jobs(end+1,:) = {'hybrid',4,s}; end %#ok<AGROW>
if nargin<1, jobSel = 1:size(jobs,1); end
for j = jobSel(jobSel<=size(jobs,1))
    [kind,K,seed] = jobs{j,:};
    f = fullfile(projectRoot(),'cache',sprintf('e1_%s_K%d_s%d.mat',kind,K,seed));
    if exist(f,'file'), continue, end
    t = tic; M = fitModel(kind,A,cfg,K,seed); [P,PX] = applyModel(M,B,cfg);
    E.lon = single(P-B.Y); E.lat = single(PX-B.X); E.kind = kind; E.K = K; E.seed = seed; %#ok<STRNU>
    save(f,'-struct','E','-v7');
    if ~strcmp(kind,'knn'), save(strrep(f,'e1_','m1_'),'M','-v7'); end
    fprintf('%-7s K%d s%d  %s  (%.0f s)\n',kind,K,seed,sprintf('%6.2f',scoreRmse(P,B.Y,cfg)),toc(t));
end
end
