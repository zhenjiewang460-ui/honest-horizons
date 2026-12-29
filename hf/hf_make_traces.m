function hf_make_traces(name,part,nPart,kind,level)
%HF_MAKE_TRACES  Closed-loop runs of the frozen controllers plus look-ahead of their own jerk.
%   HF_MAKE_TRACES('C')              recorded traffic, block C (contained in the package)
%   HF_MAKE_TRACES('B',1,1,'brake',4)  invented stop of the followed car at 15 s
%   HF_MAKE_TRACES('B',1,1,'smooth')   followed cars smoothed over 1.1 s, a diagnosis of the
%                                    measurement noise. It uses future samples, never for warnings.
%   Blocks B, C2, I1, I2, I3 need the files of the V1 package in data/processed.
%   Writes hf/data/part_*.mat; HF_COLLECT joins the parts.
if nargin<2, part = 1; nPart = 1; end
if nargin<4, kind = 'none'; end
if nargin<5, level = 0; end
cfg = hhConfig(); root = projectRoot(); [f,~,cfg] = siteOf(name,cfg); S = loadBlock(f); yr = sgSmooth(S.y,S.seg,cfg.refWin); bad = trackingFault(S);
if strcmp(kind,'smooth'), S.y = yr; end
% controllers: 1 reactive, 2 preview as accepted, 3 the same without the braking guard of V2
E = causalStates(S,cfg); L = sceneGraph(S,E,cfg); n = 60; if name(1)=='I', n = 30; elseif name(1)=='B', n = 24; end
v = loopVehicles(S,name,cfg,n); v = v(part:nPart:end); C = v2Controllers('guard'); G = C.par(2,:); G(8:9) = [-99 -1]; C.par(3,:) = G; tb = 15; X = {}; Ts = cfg.Ts; m = 50;
Q = load(fullfile(root,'models','frozen','final_s1.mat')); P = exportPredictor(Q.P,cfg);
for i = 1:numel(v)
    sc = makeScenario(S,E,L,yr,v(i),cfg); b = bad(S.veh==v(i));
    if strcmp(kind,'brake')
        k = round(tb/Ts)+1; if (sc.truth(k)-sc.truth(k-5))/(5*Ts)<3, continue, end
        sc = cutScenario(injectEvent(sc,kind,level,tb,Ts),k+150); b = b(1:sc.n);
    end
    for c = 1:3
        par = accParameters(C.par(c,:)); mode = C.par(c,1); R = simulateReference(sc,P,mode,par); N = sc.n;
        r.block = name; r.kind = kind; r.level = level; r.veh = v(i); r.ctrl = c; r.n = N; r.fault = b; r.tau = P.tauAct;
        r.a = single(R.a); r.v = single(R.v); r.gap = single(R.gap); r.vL = single([0;diff(sc.truth)/Ts]); r.aT = single(R.X(:,3)); r.trust = R.trust>0.5; r.q = [];
        if ~strcmp(kind,'smooth') && c<3, r.q = hfLookAhead(R,sc,mode,par,P,Ts,m); end
        X{end+1} = r; %#ok<AGROW>
    end
end
save(fullfile(root,'hf','data',sprintf('part_%s_%s%g_%dof%d.mat',name,kind,level,part,nPart)),'X','-v7'); fprintf('%s %s %g part %d of %d: %d runs\n',name,kind,level,part,nPart,numel(X));
end
