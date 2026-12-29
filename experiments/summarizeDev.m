function D = summarizeDev()
%SUMMARIZEDEV  Tables of experiments 1 and 2 with vehicle-level bootstrap CIs.
cfg = hhConfig(); root = projectRoot(); c = fullfile(root,'cache'); hhSeed(cfg.seed+1); nB = 400;
B = loadWindows('B',cfg); col = [5 10 15 20 25];
fid = fopen(fullfile(root,'results','dev_benchmark.csv'),'w');
fprintf(fid,'model,leaders,seeds,rmse1,rmse2,rmse3,rmse4,rmse5,rmse5_lo,rmse5_hi,rmse_mean,lat_rmse5\n');
M = {'cv',0;'ca',0;'idm',4;'wave',1;'wave',2;'wave',3;'wave',4;'knn',4;'ridge',0;'ridge',1;'ridge',2;'ridge',3;'ridge',4;'gru',0;'gru',1;'gru',2;'gru',3;'gru',4;'hybrid',4};
for i = 1:size(M,1)
    f = dir(fullfile(c,sprintf('e1_%s_K%d_s*.mat',M{i,1},M{i,2}))); E2 = 0; L2 = 0; nS = numel(f);
    for q = 1:nS, T = load(fullfile(c,f(q).name)); E2 = E2+double(T.lon).^2/nS; L2 = L2+double(T.lat).^2/nS; end
    r = sqrt(mean(E2,1)); ci = clusterBoot(E2(:,25),B.veh,nB);
    D.name{i} = M{i,1}; D.K(i) = M{i,2}; D.rmse(i,:) = r; D.ci(i,:) = ci'; D.E5{i} = E2(:,25);
    fprintf(fid,'%s,%d,%d,%s,%.3f,%.3f,%.3f,%.3f\n',M{i,1},M{i,2},nS,strjoin(arrayfun(@(x) sprintf('%.3f',x),r(col),'UniformOutput',false),','),ci,sqrt(mean(E2(:))),sqrt(mean(L2(:,25))));
end
fclose(fid);
fid = fopen(fullfile(root,'results','dev_leakage.csv'),'w'); fprintf(fid,'part,condition,model,seeds,n_train,rmse1,rmse3,rmse5,diff5_vs_honest,diff_lo,diff_hi,diff5_percent\n');
Q = {1,'window','block';1,'vehicle','block';1,'block','block';2,'sg11','causal';2,'sg21','causal';2,'sg41','causal'}; md = {'knn','ridge','gru'};
D.leak = nan(6,3,4);
for i = 1:6, for m = 1:3
    [E2,id,nS,nT] = get2(Q{i,1},Q{i,2},md{m}); if isempty(E2), continue, end
    if Q{i,1}==1, R2 = get2(1,'block',md{m}); else, j = find(strcmp(D.name,md{m}) & D.K==4); T = 0; f = dir(fullfile(c,sprintf('e1_%s_K4_s*.mat',md{m}))); for q = 1:numel(f), t = load(fullfile(c,f(q).name)); T = T+double(t.lon).^2/numel(f); end, R2 = T; end
    if Q{i,1}==2                                     % same windows in both conditions
        t = load(fullfile(c,sprintf('win_B_%s.mat',Q{i,2}))); ka = t.W.veh*1e5+round(t.W.t0); kb = B.veh*1e5+round(B.t0);
        [~,ia,ib] = intersect(ka,kb); E2 = E2(ia,:); R2 = R2(ib,:); id = B.veh(ib);
    end
    d = sqrt(mean(E2(:,25)))-sqrt(mean(R2(:,25))); ci = clusterBoot(E2(:,25),id,nB,R2(:,25)); b = sqrt(mean(R2(:,25)));
    D.leak(i,m,:) = [d/b ci(1)/b ci(2)/b sqrt(mean(E2(:,25)))]*100; D.leak(i,m,4) = D.leak(i,m,4)/100;
    r = sqrt(mean(E2,1)); fprintf(fid,'%d,%s,%s,%d,%d,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.1f\n',Q{i,1},Q{i,2},md{m},nS,nT,r(5),r(15),r(25),d,ci,100*d/b);
end, end
fclose(fid); save(fullfile(c,'dev_summary.mat'),'D','-v7');

    function [E2,id,n,nT] = get2(p,cond,kind)
        f = dir(fullfile(c,sprintf('e2_p%d_%s_%s_s*.mat',p,cond,kind))); n = numel(f); E2 = []; id = []; nT = 0; if n==0, return, end
        E2 = 0; for q = 1:n, T = load(fullfile(c,f(q).name)); E2 = E2+double(T.lon).^2/n; end, id = T.veh; nT = T.nTrain;
    end
end
