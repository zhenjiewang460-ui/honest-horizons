function T = exp5_uncertainty(P,name,cfg,tag)
%EXP5_UNCERTAINTY  Do 90 % intervals keep their promise when traffic changes?
%   Four interval constructions around the same point forecast:
%     constant   one width per horizon (split conformal on |error|)
%     scaled     width follows the predicted error scale
%     regime     scaled, separate quantile per traffic regime
%     online     scaled, multiplier tracked over time with delayed feedback
W = loadWindows(name,cfg); [E,Z,g] = pipelineErrors(P,W,cfg);
s = scalePredict(P.U,Z,g); R = abs(E)./s; n = numel(g); one = ones(n,1); a = cfg.alpha;
H.constant = P.qAbs(one,:); H.scaled = s.*P.q(one,:); H.regime = s.*P.qReg(g,:);
[H.online,T.track] = onlineConformal(s,R,W.t0,P.q,a,cfg.aciGamma,cfg);
T.names = fieldnames(H); T.h = cfg.h; T.t = unique(W.t0); hhSeed(1);
[~,~,u] = unique(W.veh); G = max(u); nv = accumarray(u,1);
for i = 1:4
    h = H.(T.names{i}); M = intervalScores(E,h,a); T.cov(i,:) = M.cov; T.width(i,:) = M.width; T.winkler(i,:) = M.winkler;
    for k = 1:5, m = intervalScores(E,h,a,g==k); T.covReg(i,k,:) = m.cov; end
    hit = accumarray(u,double(abs(E(:,25))<=h(:,25))); b = zeros(500,1);
    for q = 1:500, r = randi(G,G,1); b(q) = sum(hit(r))/sum(nv(r)); end, b = sort(b); T.ci5(i,:) = b([13 488]);
    mm = floor(W.t0/60)+1; T.covMin(i,:) = accumarray(mm,double(abs(E(:,25))<=h(:,25)))'./max(accumarray(mm,1)',1);
end
T.nReg = accumarray(g,1,[5 1])'; T.rmse = scoreRmse(E,0*E,cfg);
fprintf('--- %s on block %s, nominal %.0f %%\n',tag,name,100*(1-a));
for i = 1:4
    fprintf('%-9s cover 1/3/5 s %.3f %.3f %.3f [%.3f %.3f] | width5 %5.2f | winkler5 %5.2f | by regime %s | worst minute %.2f\n',T.names{i}, ...
        T.cov(i,[5 15 25]),T.ci5(i,:),T.width(i,25),T.winkler(i,25),sprintf('%.2f ',T.covReg(i,:,25)),min(T.covMin(i,:)));
end
end
