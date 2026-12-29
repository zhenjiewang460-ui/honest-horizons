function T = v2_loop(name,part,nPart,kind,level,set)
%V2_LOOP  Closed-loop runs of the V2 stress protocol (docs/PROTOCOL_V2.md, S1-S5).
%   T.M is run x metric x controller. Metrics 1-7 as in LOOPMETRICS (from 4 s on),
%   8 smallest distance of the whole run, 9 smallest distance after the event,
%   10 speed difference at first contact (0 = no contact), 11 gap right after the event.
%   KIND 'none' (default), 'brake' or 'cutin'; LEVEL see INJECTEVENT. SET see V2CONTROLLERS.
if nargin<4, kind = 'none'; level = 0; end
if nargin<6, set = 'ablation'; if ~strcmp(kind,'none'), set = 'events'; end, end
cfg = hhConfig(); root = projectRoot(); S = loadBlock(siteOf(name,cfg)); [~,~,cfg] = siteOf(name,cfg); ev = ~strcmp(kind,'none');
E = causalStates(S,cfg); L = sceneGraph(S,E,cfg); yr = sgSmooth(S.y,S.seg,cfg.refWin); n = 60; if name(1)=='I', n = 30; elseif name(1)=='B', n = 24; end
v = loopVehicles(S,name,cfg,n); v = v(part:nPart:end); [C,T.names] = v2Controllers(set); tb = 15; vmin = 3; if strcmp(kind,'cutin'), vmin = 6; end
for s = 1:3, Q = load(fullfile(root,'cache',sprintf('final_s%d.mat',s))); P{s} = exportPredictor(Q.P,cfg); end %#ok<AGROW>
T.M = zeros(0,11,numel(C.seed)); T.veh = [];
for i = 1:numel(v)
    sc = makeScenario(S,E,L,yr,v(i),cfg); k = 1;
    if ev
        k = round(tb/cfg.Ts)+1; if (sc.truth(k)-sc.truth(k-5))/(5*cfg.Ts)<vmin, continue, end
        sc = cutScenario(injectEvent(sc,kind,level,tb,cfg.Ts),k+150);
    end
    T.veh(end+1,1) = v(i); q = numel(T.veh);
    for m = 1:numel(C.seed)
        Q = P{C.seed(m)}; Q.Kvis = C.leaders(m); if ~C.online(m), Q.gam = 0; end
        R = simulateReference(sc,Q,C.par(m,1),accParameters(C.par(m,:))); x = [0;diff(sc.truth)/cfg.Ts]; h = find(R.gap<=0 & (1:sc.n)'>=k,1);
        dv = 0; if ~isempty(h), dv = max(R.v(h)-x(h),0.01); end
        T.M(q,:,m) = [loopMetrics(R,cfg.Ts) min(R.gap) min(R.gap(k:end)) dv R.gap(k)];
    end
end
save(fullfile(root,'cache',sprintf('v2_%s_%s_%s%g_%d.mat',set,name,kind,level,part)),'T','-v7');
fprintf('%s %s %s %g part %d of %d: %d runs per controller\n',set,name,kind,level,part,nPart,numel(T.veh));
end
