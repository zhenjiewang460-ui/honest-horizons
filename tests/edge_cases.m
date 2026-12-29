% EDGE_CASES  Robustness and leakage checks of V2 (synthetic inputs unless noted).
% Complements run_tests.m. Every check prints a number; a failure stops with an error.
cfg = hhConfig(); root = projectRoot(); T = load(fullfile(root,'models','hh_predictor.mat')); P = T.P;
S = loadBlock(fullfile(root,'data','sample','us101_sample.mat')); E = causalStates(S,cfg); L = sceneGraph(S,E,cfg);
yr = sgSmooth(S.y,S.seg,cfg.refWin); [~,o] = sort(accumarray(S.veh,1),'descend'); par = accParameters();
fprintf('Edge cases, %s\n',versionText());

% 1 future scrambling: inputs and forecasts may not change if everything after t* changes
lim = [0 max(S.t)]; r = struct('y',yr,'x',sgSmooth(S.x,S.seg,cfg.refWin)); W = makeWindows(S,E,L,r,cfg,lim);
ts = median(W.t0); hhSeed(1); S2 = S; f = S.t>ts; S2.y(f) = S.y(f)+50*randn(nnz(f),1); S2.x(f) = S.x(f)+3*randn(nnz(f),1); S2.lane(f) = randi(5,nnz(f),1);
E2 = causalStates(S2,cfg); L2 = sceneGraph(S2,E2,cfg); W2 = makeWindows(S2,E2,L2,r,cfg,lim); a = W.t0<=ts; b = W2.t0<=ts;
i1 = find(a & ismember(W.row,W2.row(b))); [~,j] = ismember(W.row(i1),W2.row); d = 0;
f = {'y0','x0','v0','a0','u0','lY','lV','lA','lH','hV','hA','hU','hX','hG','hDV','hLA','fGap','fV','vL','vR'};
for i = 1:numel(f), u = double(W.(f{i})(i1,:)); w = double(W2.(f{i})(j,:)); assert(isequal(isnan(u),isnan(w)),f{i}); q = abs(u-w); d = max([d;q(:)]); end
assert(numel(i1)==nnz(a) && d==0); fprintf('1  future scrambled after t* = %.0f s: %d windows, largest input change %g (recorded data)\n',ts,numel(i1),d);

% 2 the check above must be able to fail: the zero-phase pipeline uses the future
z = E; z.v = centralDiff(yr,S.seg,cfg.Ts); y2 = sgSmooth(S2.y,S.seg,cfg.refWin); z2 = centralDiff(y2,S.seg,cfg.Ts); i = W.row(i1); d = max(abs(z.v(i)-z2(i)));
assert(d>0.1); fprintf('2  control: zero-phase speed at t0 does change, by up to %.0f m/s\n',d);

% 3 missing and invalid sensor values
sc = makeScenario(S,E,L,yr,o(1),cfg); R0 = simulateReference(sc,P,3,par); s1 = sc; hhSeed(2);
q = rand(sc.n,6)<0.05; q(1,:) = false; s1.meas(q) = NaN; q = rand(sc.n,6)<0.01; q(1,:) = false; s1.meas(q) = Inf; R = simulateReference(s1,P,3,par);
assert(allFinite(R)); fprintf('3  5 %% NaN and 1 %% Inf in the sensors: finite, smallest distance %.2f m (clean %.2f m)\n',min(R.gap),min(R0.gap));
s1 = sc; s1.meas(100:119,1) = NaN; R = simulateReference(s1,P,3,par); assert(allFinite(R)); fprintf('4  leader lost for 2 s: finite, largest gap change %.2f m\n',max(abs(R.gap-R0.gap)));

% 5 first sample invalid: there is no position to start from
s1 = sc; s1.meas(1:5,1) = NaN; R = simulateReference(s1,P,3,par); assert(allFinite(R)); fprintf('5  sensor starts 0.5 s late: finite, smallest distance %.2f m\n',min(R.gap));

% 6 very short tracks
for n = [1 2 6 41 45], R = simulateReference(cutScenario(sc,n),P,3,par); assert(allFinite(R) && numel(R.gap)==n); end, fprintf('6  tracks of 1, 2, 6, 41 and 45 samples run\n');

% 7 leader stands still from the start; ego starts 5 m behind at 0 m/s (synthetic)
n = 600; s1 = struct('n',n,'len',repmat([5 0 0 0 0],n,1),'truth',100*ones(n,1),'adj',zeros(n,4),'v0',0,'s0',90);
s1.meas = [100*ones(n,1) zeros(n,4) 2*ones(n,1)]; s1.id = [7*ones(n,1) zeros(n,4)]; R = simulateReference(s1,P,3,par);
assert(allFinite(R) && min(R.gap)>0 && R.v(end)<0.05); fprintf('7  standing leader: ego stops, smallest distance %.2f m, final speed %.3f m/s\n',min(R.gap),R.v(end));

% 8 random controller inputs: finite, acceleration within limits, jerk within limits
hhSeed(3); w = 0; jm = 0; hi = -inf; lo = inf;
for i = 1:20000
    p = cumsum(rand(1,25)*8); h = rand(1,25).*(1:25); ap = -8+9.5*rand; g = -5+100*rand; v = 40*rand(1,2); tr = rand>0.5; m = randi(4)-1; k = randi(100);
    c = hhStepController(g,v(1),v(2),ap,p,h,k,tr,m,par,0.1,-10+13*rand); w = w+~isfinite(c); hi = max(hi,c-max(ap,par(5))); lo = min(lo,c); jm = max(jm,abs(c-ap)/0.1);
end
assert(w==0 && hi<1e-9 && lo>=-8-0.5-1e-9 && jm<=4*par(9)+1e-9); fprintf('8  20000 random controller inputs: finite, lowest command %.2f m/s^2, largest jerk %.1f m/s^3\n',lo,jm);

% 9 random but bounded predictor inputs
hhSeed(4); w = 0; for i = 1:2000, H = [40*rand(1,31);-8+12*rand(1,31);randn(1,31);20*rand(1,31);120*rand(1,31);-20+40*rand(1,31);-8+12*rand(1,31);double(rand(1,31)>0.5)]; z = [randn(1,25)*30]; [p,s] = hhStepPredictor(H,z,50,P.W,P.R,P.b,P.D,P.d,P.O,P.o,P.nq,P.nz,P.ny,P.Us,P.Ub); w = w+~(all(isfinite([p s])) && all(p>=0) && all(s>0)); end
fprintf('9  2000 random predictor inputs: %d not finite, negative or without width\n',w); assert(w==0);
fprintf('edge cases PASSED\n');
