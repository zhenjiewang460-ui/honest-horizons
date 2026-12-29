function T = exp7_closedloop(Q,name,cfg,nVeh,flt,tag,C,part,nPart)
%EXP7_CLOSEDLOOP  Does a better forecast make a better follower?
%   An ego car follows NVEH recorded vehicles that were not used for training.
%   All controllers share the same ACC law and limits (see HHSTEPCONTROLLER).
%   C lists the conditions, see ACCCONDITIONS; metrics see LOOPMETRICS. The last
%   printed column is the smallest distance over ALL runs, not a mean.
%   PART, NPART: use every NPART-th vehicle only, to share work between processes.
if nargin<7, C = accConditions(); end
S = loadBlock(siteOf(name,cfg)); [~,~,cfg] = siteOf(name,cfg);
E = causalStates(S,cfg); L = sceneGraph(S,E,cfg); yr = sgSmooth(S.y,S.seg,cfg.refWin);
ok = loopVehicles(S,name,cfg,nVeh); if nargin>7, ok = ok(part:nPart:end); end
nC = size(C,1); T.C = C; T.M = zeros(numel(ok),7,nC); T.veh = ok;
for i = 1:numel(ok)
    sc = makeScenario(S,E,L,yr,ok(i),cfg,flt);
    for m = 1:nC
        R = simulateReference(sc,Q,C(m,1),accParameters(C(m,:))); T.M(i,:,m) = loopMetrics(R,cfg.Ts);
    end
end
T.names = {'min time gap','time below 0.9 s','rms jerk','strongest braking','mean time gap','rms accel','smallest distance'}; nm = {'reactive','preview CV','preview GRU','GRU + bound'};
fprintf('--- %s: %d vehicles\n%-18s %s\n',tag,numel(ok),'',sprintf('%-18s',T.names{:}));
for m = 1:nC, fprintf('%-12s Tg%.2f h%.1f k2 %.2f k1 %.2f s0 %.1f %s\n',nm{C(m,1)+1},C(m,2:6),sprintf('%-9.3f',mean(T.M(:,1:6,m),1),min(T.M(:,7,m)))); end
end
