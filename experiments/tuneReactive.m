function T = tuneReactive(name,nVeh,G)
%TUNEREACTIVE  Give the reactive ACC a fair chance: grid over its gains.
%   T = TUNEREACTIVE('B',20) scores rows G = [Tg k1 k2 s0] on development
%   vehicles. The leader estimate does not depend on the ego car, so it is computed
%   once per vehicle. Selection rule, also applied to the preview controllers:
%   lowest rms jerk among settings that never come closer than 1.5 m, spend at most
%   1 % of the time below 0.9 s and keep a mean time gap of at most 2.0 s.
cfg = hhConfig(); par = accParameters(); S = loadBlock(siteOf(name,cfg));
E = causalStates(S,cfg); L = sceneGraph(S,E,cfg); yr = sgSmooth(S.y,S.seg,cfg.refWin);
ok = loopVehicles(S,name,cfg,nVeh); M = zeros(numel(ok),7,size(G,1)); Gy = kfGains(cfg.Ts,cfg.kf.sigJerk,cfg.kf.sigPos,100,3); Gx = kfGains(cfg.Ts,cfg.kf.sigLatA,cfg.kf.sigLat,100,2);
for i = 1:numel(ok)
    sc = makeScenario(S,E,L,yr,ok(i),cfg,struct('sigma',0,'drop',0,'delay',0));
    X = zeros(4,6); c = zeros(1,5); id = c; Z = zeros(sc.n,2);
    for k = 1:sc.n, [X,c,id] = hhStepEstimator(X,c,id,sc.meas(k,:),sc.id(k,:),sc.v0,Gy,Gx,cfg.Ts); Z(k,:) = X(1:2,1)'; end
    for m = 1:size(G,1)
        q = par; q([2 3 4 1]) = G(m,:); s = sc.s0; v = sc.v0; a = 0; ap = 0; R.gap = zeros(sc.n,1); R.v = R.gap; R.a = R.gap;
        for k = 1:sc.n
            u = hhStepController(Z(k,1)-sc.len(k,1)-s,Z(k,2),v,ap,zeros(1,25),zeros(1,25),k,0,0,q,cfg.Ts);
            R.gap(k) = sc.truth(k)-sc.len(k,1)-s; R.v(k) = v; R.a(k) = a; ap = u;
            s = s+cfg.Ts*v; v = max(v+cfg.Ts*a,0); a = a+cfg.Ts/0.4*(u-a);
        end
        M(i,:,m) = loopMetrics(R,cfg.Ts);
    end
end
T.G = G; T.M = M; T.sum = squeeze(mean(M,1))'; T.sum(:,7) = squeeze(min(M(:,7,:),[],1)); T.veh = ok;
end
