function F = final_evaluate(name)
%FINAL_EVALUATE  Score the frozen models once on a locked block.
%   F = FINAL_EVALUATE('C')  temporal hold-out, US-101 08:20-08:35 (default)
%   F = FINAL_EVALUATE('I1') external site, I-80 (I1, I2, I3)
%   F = FINAL_EVALUATE('C2') minutes of US-101 that the public mirror had lost
%   Models were trained on A and calibrated on B; nothing is refitted here.
if nargin<1, name = 'C'; end
cfg0 = hhConfig(); root = projectRoot(); c = fullfile(root,'cache'); nB = 500;
[~,~,cfg] = siteOf(name,cfg0); W = loadWindows(name,cfg0); hhSeed(cfg.seed+2);
F.name = name; F.nWin = numel(W.veh); F.nVeh = numel(unique(W.veh)); F.speed = mean(W.v0);
% ---- point forecasts ---------------------------------------------------------
M = {'cv',0;'ca',0;'idm',4;'wave',1;'wave',2;'ridge',0;'ridge',1;'ridge',2;'ridge',3;'ridge',4;'gru',0;'gru',1;'gru',2;'gru',3;'gru',4;'hybrid',4};
for i = 1:size(M,1)
    f = dir(fullfile(c,sprintf('m1_%s_K%d_s*.mat',M{i,1},M{i,2}))); E2 = 0; L2 = 0;
    for q = 1:numel(f)
        T = load(fullfile(c,f(q).name)); [P,PX] = applyModel(T.M,W,cfg);
        E2 = E2+(P-W.Y).^2/numel(f); L2 = L2+(PX-W.X).^2/numel(f);
    end
    F.model{i} = M{i,1}; F.K(i) = M{i,2}; F.rmse(i,:) = sqrt(mean(E2,1)); F.lat(i,:) = sqrt(mean(L2,1)); F.E5{i} = E2(:,25);
    F.ci(i,:) = clusterBoot(E2(:,25),W.veh,nB)';
end
F.regime = regimeOf(W);
for i = 1:size(M,1), for k = 1:5, F.rmseReg(i,k) = sqrt(mean(F.E5{i}(F.regime==k))); end, end
g = find(strcmp(F.model,'gru') & F.K==4); id = @(m,k) find(strcmp(F.model,m) & F.K==k);
pr = {'GRU K4 vs ridge K4',g,id('ridge',4);'GRU K4 vs IDM',g,id('idm',4);'GRU K4 vs GRU K1',g,id('gru',1);'GRU K1 vs GRU K0',id('gru',1),id('gru',0);'hybrid vs GRU K4',id('hybrid',4),g};
% ---- filter leakage ----------------------------------------------------------
V = leakyWindows(name,21,cfg0); E2 = 0; f = dir(fullfile(c,'final_leaky_s*.mat'));
for q = 1:numel(f), T = load(fullfile(c,f(q).name)); E2 = E2+(applyModel(T.M,V,cfg)-V.Y).^2/numel(f); end
[~,ia,ib] = intersect(V.veh*1e5+round(V.t0),W.veh*1e5+round(W.t0)); F.leaky = sqrt(mean(E2(ia,:),1));
F.pairs = {};
for i = 1:size(pr,1)
    d = sqrt(mean(F.E5{pr{i,2}}))-sqrt(mean(F.E5{pr{i,3}})); ci = clusterBoot(F.E5{pr{i,2}},W.veh,nB,F.E5{pr{i,3}})';
    F.pairs(end+1,:) = {pr{i,1},d,ci(1),ci(2),100*d/sqrt(mean(F.E5{pr{i,3}}))};
end
d = sqrt(mean(E2(ia,25)))-sqrt(mean(F.E5{g}(ib))); ci = clusterBoot(E2(ia,25),W.veh(ib),nB,F.E5{g}(ib))';
F.pairs(end+1,:) = {'zero-phase inputs vs causal (GRU)',d,ci(1),ci(2),100*d/sqrt(mean(F.E5{g}(ib)))};
F.leak1s = 100*(F.leaky(5)/F.rmse(g,5)-1);
% ---- uncertainty, robustness, closed loop (pipeline trained on A, calibrated on B)
for s = 1:3
    T = load(fullfile(c,sprintf('final_s%d.mat',s))); P = T.P;
    [E,~,~,~,PX] = pipelineErrors(P,W,cfg); F.pipe(s,:) = scoreRmse(E,0*E,cfg); F.pipeLat(s,:) = scoreRmse(PX,W.X,cfg);
    if s==1, F.unc = exp5_uncertainty(P,name,cfg,'final pipeline'); F.rob = exp6_robustness(P,name,cfg,'final pipeline'); end
end
for s = 1:2
    F.loop{s} = final_loop(name,s,0,0); if isempty(F.loop{s}), F.loop{s} = final_loop(name,s); end
end
if strcmp(name,'C'), F.style = exp3_style({'A',name}); end
F.E5 = []; F.regime = []; F = judgeHypotheses(F);
save(fullfile(c,['final_' name '.mat']),'F','-v7'); writeFinal(F,root);
end

function writeFinal(F,root)
f = fopen(fullfile(root,'results',['final_' F.name '_benchmark.csv']),'w');
fprintf(f,'model,leaders,rmse1,rmse2,rmse3,rmse4,rmse5,rmse5_lo,rmse5_hi,lat_rmse5,rmse5_free,rmse5_braking,rmse5_accel,rmse5_slow,rmse5_steady\n');
for i = 1:numel(F.model), fprintf(f,'%s,%d,%s,%.3f,%.3f,%.3f,%s\n',F.model{i},F.K(i),csv(F.rmse(i,5:5:25)),F.ci(i,:),F.lat(i,25),csv(F.rmseReg(i,:))); end, fclose(f);
f = fopen(fullfile(root,'results',['final_' F.name '_hypotheses.csv']),'w'); fprintf(f,'comparison,diff_rmse5_m,lo,hi,percent\n');
for i = 1:size(F.pairs,1), fprintf(f,'%s,%.3f,%.3f,%.3f,%.1f\n',F.pairs{i,:}); fprintf('%-36s %+.3f m [%+.3f %+.3f]  %+.1f %%\n',F.pairs{i,:}); end, fclose(f);
f = fopen(fullfile(root,'results',['final_' F.name '_intervals.csv']),'w'); fprintf(f,'method,cover1,cover3,cover5,cover5_lo,cover5_hi,width5,winkler5,free,braking,accel,slow,steady,worst_minute\n'); U = F.unc;
for i = 1:4, fprintf(f,'%s,%s,%s,%.2f,%.2f,%s,%.3f\n',U.names{i},csv(U.cov(i,[5 15 25])),csv(U.ci5(i,:)),U.width(i,25),U.winkler(i,25),csv(U.covReg(i,:,25)),min(U.covMin(i,:))); end, fclose(f);
f = fopen(fullfile(root,'results',['final_' F.name '_robustness.csv']),'w'); fprintf(f,'factor,level,rmse1,rmse3,rmse5,cover1,cover3,cover5\n'); R = F.rob;
for k = 1:5, fprintf(f,'leaders,%d,%s,%s\n',k-1,csv(R.rK(k,:)),csv(R.cK(k,:))); end
for k = 1:5, fprintf(f,'noise_m,%.1f,%s,%s\nnoise_m_online,%.1f,%s,%s\n',R.sig(k),csv(R.rN(k,:)),csv(R.cN(k,:)),R.sig(k),csv(R.rN(k,:)),csv(R.oN(k,:))); end
for k = 1:4, fprintf(f,'latency_s,%.1f,%s,%s\n',R.lat(k),csv(R.rL(k,:)),csv(R.cL(k,:))); end, fclose(f);
f = fopen(fullfile(root,'results',['final_' F.name '_closedloop.csv']),'w'); fprintf(f,'sensing,controller,min_time_gap_s,share_below_0p9s,rms_jerk,strongest_braking,mean_time_gap_s,rms_accel,mean_smallest_distance_m,worst_smallest_distance_m\n');
[~,nm] = accConditions(); sn = {'clean','degraded'};
for s = 1:2, for m = 1:numel(nm), fprintf(f,'%s,"%s",%s\n',sn{s},nm{m},csv([mean(F.loop{s}.M(:,:,m),1) min(F.loop{s}.M(:,7,m))])); end, end
for s = 1:2                              % paired comparison 5 vs 2, bootstrap over vehicles
    D = F.loop{s}.M(:,:,5)-F.loop{s}.M(:,:,2); b = zeros(1000,7); n = size(D,1); for q = 1:1000, b(q,:) = mean(D(randi(n,n,1),:),1); end, b = sort(b);
    fprintf(f,'%s,"difference 5 minus 2",%s\n%s,"  95 %% lower",%s\n%s,"  95 %% upper",%s\n',sn{s},csv(mean(D,1)),sn{s},csv(b(25,:)),sn{s},csv(b(975,:)));
    fprintf('closed loop %s, GRU+bound minus tuned reactive: jerk %+.3f [%+.3f %+.3f], min time gap %+.3f [%+.3f %+.3f]\n',sn{s},mean(D(:,3)),b([25 975],3),mean(D(:,1)),b([25 975],1));
end
fclose(f);
if isfield(F,'style')
    S = F.style; f = fopen(fullfile(root,'results',['final_' F.name '_style.csv']),'w'); fprintf(f,'descriptor,r_raw,lo,hi,r_adjusted,lo,hi\n');
    for i = 1:5, fprintf(f,'%s,%s,%s,%s,%s\n',S.names{i},csv(S.raw(i)),csv(S.rawCI(i,:)),csv(S.adj(i)),csv(S.adjCI(i,:))); end
    fprintf(f,'cluster ARI k=2..4 raw,%s\ncluster ARI k=2..4 adjusted,%s\n',csv(S.ari(1,:)),csv(S.ari(2,:))); fclose(f);
end
f = fopen(fullfile(root,'results',['final_' F.name '_verdicts.csv']),'w'); fprintf(f,'hypothesis,verdict,evidence\n');
for i = 1:size(F.verdict,1), fprintf(f,'%s,%s,"%s"\n',F.verdict{i,:}); fprintf('%s %-13s %s\n',F.verdict{i,:}); end, fclose(f);
fprintf('%s: %d windows, %d vehicles, mean speed %.1f m/s | GRU 1 s with zero-phase inputs %+.0f %%\n',F.name,F.nWin,F.nVeh,F.speed,F.leak1s);
end
function s = csv(x), s = strjoin(arrayfun(@(v) sprintf('%.3f',v),x(:)','UniformOutput',false),','); end
