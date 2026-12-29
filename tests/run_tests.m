function ok = run_tests()
%RUN_TESTS  Unit tests; run in MATLAB and in GNU Octave without toolboxes.
%   Every test prints one line; the function returns true if all passed.
root = projectRoot(); addpath(fullfile(root,'src'),fullfile(root,'simulink'),fullfile(root,'experiments'));
cfg = hhConfig(); ok = true;
T = {@tGradient,@tBlank,@tCausal,@tLeaky,@tKalmanTwin,@tWaveExact,@tEligibility,@tDelayedFeedback,@tConformal,@tEmbargo,@tStepTwin,@tClosedLoop};
for i = 1:numel(T)
    nm = func2str(T{i});
    try
        msg = T{i}(cfg,root); fprintf('PASS  %-18s %s\n',nm,msg);
    catch e
        ok = false; fprintf('FAIL  %-18s %s\n',nm,e.message);
    end
end
end

function S = sampleBlock(root)
S = loadBlock(fullfile(root,'data','sample','us101_sample.mat'));
end

function m = tGradient(~,~)
hhSeed(1); N = gruInit(5,3,7,6,4); f = fieldnames(N);
for j = 1:numel(f), N.(f{j}) = double(N.(f{j})); end
X = randn(5,9,6); S = randn(3,9); Y = randn(4,9); [~,G] = gruLossGrad(N,X,S,Y,0); mx = 0; e = 1e-5;
for j = 1:numel(f), for k = 1:7:numel(N.(f{j}))
    A = N; A.(f{j})(k) = A.(f{j})(k)+e; B = N; B.(f{j})(k) = B.(f{j})(k)-e;
    g = (gruLossGrad(A,X,S,Y,0)-gruLossGrad(B,X,S,Y,0))/(2*e); mx = max(mx,abs(g-G.(f{j})(k)));
end, end
assert(mx<1e-8); m = sprintf('back-propagation vs finite differences: max error %.1e',mx);
end

function m = tBlank(cfg,root)
% With K = 0 nothing about any leader may reach a model.
S = sampleBlock(root); E = causalStates(S,cfg); L = sceneGraph(S,E,cfg); y.y = S.y; y.x = S.x;
W = subWindows(makeWindows(S,E,L,y,cfg,[0 inf]),1:500); V = W; V.lY = V.lY+9; V.lV = V.lV-3; V.lA = V.lA+1; V.hG = V.hG+5; V.hDV = V.hDV+2; V.hLA = V.hLA+1;
M.kind = 'gru'; M.K = 0; [Q1,Z1] = gruInputs(M,W,cfg); [Q2,Z2] = gruInputs(M,V,cfg);
assert(isequal(featFlat(W,cfg,0),featFlat(V,cfg,0)) && isequal(Q1,Q2) && isequal(Z1,Z2) && ~isequal(featFlat(W,cfg,1),featFlat(V,cfg,1)));
m = 'inputs with K = 0 do not change when all leaders are changed';
end

function m = tCausal(cfg,root)
% Changing the future must not change any input at or before t0.
S = sampleBlock(root); E0 = causalStates(S,cfg); L0 = sceneGraph(S,E0,cfg);
y.y = sgSmooth(S.y,S.seg,cfg.refWin); y.x = sgSmooth(S.x,S.seg,cfg.refWin);
W0 = makeWindows(S,E0,L0,y,cfg,[0 inf]); tc = median(W0.t0);
S1 = S; k = S.t>tc+0.05; hhSeed(2); S1.y(k) = S.y(k)+5*randn(sum(k),1); S1.x(k) = S.x(k)+randn(sum(k),1);
E1 = causalStates(S1,cfg); L1 = sceneGraph(S1,E1,cfg); W1 = makeWindows(S1,E1,L1,y,cfg,[0 inf]);
a = subWindows(W0,W0.t0<=tc); b = subWindows(W1,W1.t0<=tc);
key = @(w) w.veh*1e6+round(w.t0*10); [~,ia,ib] = intersect(key(a),key(b)); assert(numel(ia)>100);
d = max(max(abs(featFlat(subWindows(a,ia),cfg)-featFlat(subWindows(b,ib),cfg)))); assert(d==0);
m = sprintf('%d windows: inputs identical after the future was randomised',numel(ia));
end

function m = tLeaky(cfg,root)
% The same perturbation test must FAIL for zero-phase inputs (test of the test).
S = sampleBlock(root); tc = median(S.t); S1 = S; k = S.t>tc; S1.y(k) = S.y(k)+5;
a = sgSmooth(S.y,S.seg,cfg.refWin); b = sgSmooth(S1.y,S.seg,cfg.refWin); d = max(abs(a(~k)-b(~k)));
assert(d>0.1); m = sprintf('zero-phase filter reacts to the future (%.2f m), as intended for targets only',d);
end

function m = tKalmanTwin(cfg,root)
% Batch filter and recursive Simulink filter agree.
S = sampleBlock(root); E = causalStates(S,cfg); f = find(diff([0;S.seg])~=0); r = (f(5):f(6)-1)';
Gy = kfGains(cfg.Ts,cfg.kf.sigJerk,cfg.kf.sigPos,100,3); Gx = kfGains(cfg.Ts,cfg.kf.sigLatA,cfg.kf.sigLat,100,2);
X = zeros(4,6); c = zeros(1,5); id = c; d = 0;
for k = 1:numel(r)
    [X,c,id] = hhStepEstimator(X,c,id,[S.y(r(k)) 0 0 0 0 S.x(r(k))],[1 0 0 0 0],12,Gy,Gx,cfg.Ts);
    d = max([d abs(X(1:3,1)'-[E.y(r(k)) E.v(r(k)) E.a(r(k))]) abs(X(1:2,6)'-[E.x(r(k)) E.u(r(k))])]);
end
assert(d<1e-6); m = sprintf('recursive vs batch Kalman filter: max difference %.1e',d);
end

function m = tWaveExact(cfg,~)
% In a platoon that obeys Newell's model exactly, the wave forecast is exact.
tau = 1.2; dj = 7; h = cfg.h; f = @(t) 12*t+6*sin(0.5*t);
W.v0 = 12+3*cos(0.5*(-4*tau)); W.lY = zeros(1,4); W.lV = W.lY; W.lH = zeros(1,4*cfg.nLeadHist); y0 = f(-4*tau)-4*dj;
for k = 1:4
    g = @(t) f(t-(4-k)*tau)-(4-k)*dj; W.lY(k) = g(0)-y0; W.lV(k) = 12+3*cos(0.5*(-(4-k)*tau));
    W.lH((k-1)*cfg.nLeadHist+(1:cfg.nLeadHist)) = g(-(cfg.nLeadHist-1:-1:0)*0.2)-y0;
end
p.tau = tau; p.w = 1; p.K = 4; P = predictWave(W,cfg,p); Y = f(h-4*tau)-4*dj-y0; j = h<=4*tau;
e = max(abs(P(j)-Y(j))); assert(e<0.03); m = sprintf('max error %.3f m up to %.1f s (interpolation only)',e,4*tau);
end

function m = tEligibility(cfg,root)
S = sampleBlock(root); E = causalStates(S,cfg); L = sceneGraph(S,E,cfg); y.y = S.y; y.x = S.x;
W = makeWindows(S,E,L,y,cfg,[0 max(S.t)]); assert(W.nLost/W.nEligible<0.01);
m = sprintf('%d of %d eligible windows lost their future (no survivorship selection)',W.nLost,W.nEligible);
end

function m = tDelayedFeedback(cfg,~)
% The tracker must ignore errors whose outcome is not yet observable.
n = 60; t0 = (0:n-1)'; s = ones(n,25); R = 0.5*ones(n,25); R2 = R; R2(41:end,:) = 9;
a = onlineConformal(s,R,t0,ones(1,25),0.1,0.05,cfg); b = onlineConformal(s,R2,t0,ones(1,25),0.1,0.05,cfg);
assert(isequal(a(1:41,:),b(1:41,:))); assert(isequal(a(1:45,25),b(1:45,25)) && ~isequal(a(46,25),b(46,25)));
m = 'a 5 s forecast issued at t influences intervals from t+5 s on, not earlier';
end

function m = tConformal(~,~)
hhSeed(4); c = zeros(200,1);
for q = 1:200, r = abs(randn(300,1)); x = conformalQuantile(r,0.1,(1:300)'); c(q) = 2*normcdf_(x)-1; end
assert(abs(mean(c)-0.9)<0.01); m = sprintf('mean coverage %.3f for nominal 0.900',mean(c));
end
function p = normcdf_(x), p = 0.5*erfc(-x/sqrt(2)); end

function m = tEmbargo(~,root)
f = @(b) load(fullfile(root,'data','processed',['us101_' b '.mat']),'t0ms');
if ~exist(fullfile(root,'data','processed','us101_B.mat'),'file'), m = 'skipped: full data not present'; return, end
a = f('A'); b = f('B'); c = f('C');   %#ok<NASGU> time stamps only
la = blockLimits('A'); lb = blockLimits('B');
g1 = (b.t0ms-a.t0ms)/1000-la(2); g2 = (c.t0ms-b.t0ms)/1000-lb(2); assert(g1>=59 && g2>=59);
m = sprintf('gap between blocks: A->B %.0f s, B->C %.0f s',g1,g2);
end

function [sc,P,S,W] = demoScenario(cfg,root,flt)
S = sampleBlock(root); E = causalStates(S,cfg); L = sceneGraph(S,E,cfg); y.y = sgSmooth(S.y,S.seg,cfg.refWin); y.x = S.x;
T = load(fullfile(root,'models','hh_predictor.mat')); P = T.P;
W = makeWindows(S,E,L,y,cfg,[0 inf]);
[v,~,g] = unique(W.veh); n = accumarray(g,1); one = zeros(numel(v),1);
for i = 1:numel(v), one(i) = numel(unique(S.lane(S.veh==v(i))))==1; end
[~,i] = max(n.*one); sc = makeScenario(S,E,L,y.y,v(i),cfg,flt);
end

function m = tStepTwin(cfg,root)
% The recursive Simulink functions reproduce the batch forecasts, given the same
% surroundings (here the recorded follower instead of the ego car).
[sc,P,S,W] = demoScenario(cfg,root,struct('sigma',0,'drop',0,'delay',0)); T = load(fullfile(root,'models','hh_pipeline.mat'));
i = find(W.veh==sc.veh); r0 = find(S.veh==sc.veh,1); k = W.row(i)-r0+1; w = subWindows(W,i); F = applyModel(T.P.M,w,cfg);
same = @(q) all(all(bsxfun(@eq,sc.id(q-60:q,:),sc.id(q,:))));      % no track change in the last 6 s
X = zeros(4,6); c = zeros(1,5); id = c; H = zeros(8,31); d = [];
for n = 1:max(k)
    [X,c,id] = hhStepEstimator(X,c,id,sc.meas(n,:),sc.id(n,:),sc.v0,P.Gy,P.Gx,P.T);
    j = find(k==n); ctx = [0 0 0 sc.adj(n,:)];
    if ~isempty(j) && ~isnan(w.fGap(j)), ctx(1:3) = [w.fGap(j) w.fV(j)-w.v0(j) 1]; end
    [H,z] = hhStepFeatures(H,X,id,sc.len(n,:),ctx,4,P.maxGap);
    if ~isempty(j) && n>100 && same(n)
        p = hhStepPredictor(H,z,n,P.W,P.R,P.b,P.D,P.d,P.O,P.o,P.nq,P.nz,P.ny,P.Us,P.Ub); d(end+1) = max(abs(p-F(j,:))); %#ok<AGROW>
    end
end
assert(numel(d)>10 && max(d)<0.05); m = sprintf('%d forecasts, max |recursive - batch| = %.4f m',numel(d),max(d));
end

function m = tClosedLoop(cfg,root)
flt = struct('sigma',0.2,'drop',0.2,'delay',2); sc = demoScenario(cfg,root,flt);
[~,P] = demoScenario(cfg,root,flt); par = accParameters(); mn = inf;
for mode = 0:3, R = simulateReference(sc,P,mode,par); mn = min(mn,min(R.gap)); assert(all(isfinite(R.gap)) && min(R.gap)>0); end
m = sprintf('4 controllers with noise, drop-outs and latency: finite, smallest gap %.1f m',mn);
end
