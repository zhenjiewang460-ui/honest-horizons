function W = makeWindows(S,E,L,yref,cfg,lim)
%MAKEWINDOWS  Forecast windows with inputs from t <= t0 and targets from t > t0.
%   S raw block, E causal states, L scene graph, YREF struct with zero-phase
%   reference positions (.y,.x) used as targets.
%   LIM = [tmin tmax] keeps windows with t0-3s >= tmin and t0+5s <= tmax.
%
%   Eligibility uses the PRESENT state only. Selecting windows by "the vehicle
%   is still visible 5 s later" would condition on the future: near the end of
%   the section only slow vehicles survive that test.
n   = numel(S.y);  dec = cfg.dec;
bh  = (cfg.nHist-1)*dec;  fh = cfg.nHor*dec;  st = round(cfg.strideSec/cfg.Ts);

i   = find(E.age > round(cfg.warmSec/cfg.Ts) & mod(S.frame,st)==0 ...
     & S.lane<=cfg.nThrough & S.cls~=1 ...
     & S.t-cfg.histSec>=lim(1) & S.t+cfg.horSec<=lim(2));
i   = i(E.y(i) + cfg.horSec*E.v(i) + cfg.endMargin <= cfg.sectionEnd);
W.nEligible = numel(i);
ok  = i+fh<=n;  ok(ok) = S.seg(i(ok)+fh)==S.seg(i(ok));
W.nLost = sum(~ok);                       % reported, should be close to zero
i   = i(ok);
m   = numel(i);

H   = bsxfun(@plus,i,-bh:dec:0);          % m x nHist rows, oldest first
F   = bsxfun(@plus,i,dec:dec:fh);         % m x nHor  rows

W.row = i;  W.veh = S.veh(i);  W.t0 = S.t(i);  W.lane = S.lane(i);
W.y0  = E.y(i);  W.x0 = E.x(i);
W.Y   = reshape(yref.y(F),m,[]) - W.y0(:,ones(1,cfg.nHor));   % displacement
W.X   = reshape(yref.x(F),m,[]) - W.x0(:,ones(1,cfg.nHor));
W.laneEnd = S.lane(F(:,end));

% ---- leaders 1..K at t0 -----------------------------------------------------
K = cfg.K;
W.lY = nan(m,K); W.lV = nan(m,K); W.lA = nan(m,K); W.lLen = nan(m,K);
nL = cfg.nLeadHist;
W.lH = nan(m,K*nL,'single');               % leader paths, 5 s back, rel. to y0
r = i;
prevY = W.y0;
for k = 1:K
    g  = r>0;  nx = zeros(m,1);  nx(g) = L.lead(r(g));
    g  = nx>0;
    gap = inf(m,1); gap(g) = E.y(nx(g))-S.len(nx(g))-prevY(g);
    g  = g & gap<cfg.maxGap;
    W.lY(g,k) = E.y(nx(g))-W.y0(g);       % front-to-front distance to subject
    W.lV(g,k) = E.v(nx(g));  W.lA(g,k) = E.a(nx(g));  W.lLen(g,k) = S.len(nx(g));
    for q = 1:nL                          % column (k-1)*nL+q, oldest first
        back = (nL-q)*dec;  gg = g & E.age(max(nx,1))>back;
        W.lH(gg,(k-1)*nL+q) = E.y(nx(gg)-back)-W.y0(gg);
    end
    r = nx.*g;  prevY(g) = E.y(nx(g));
end
W.v0 = E.v(i); W.a0 = E.a(i); W.u0 = E.u(i); W.len = S.len(i);

% ---- follower ---------------------------------------------------------------
fo = L.foll(i); g = fo>0;
W.fGap = nan(m,1); W.fV = nan(m,1);
W.fGap(g) = W.y0(g)-W.len(g)-E.y(fo(g));  W.fV(g) = E.v(fo(g));
bad = W.fGap>cfg.maxGap; W.fGap(bad)=nan; W.fV(bad)=nan;
W.vL = L.vL(i); W.vR = L.vR(i);

% ---- history sequences (5 Hz) -----------------------------------------------
sz   = [m cfg.nHist];
W.hV = reshape(E.v(H),sz);  W.hA = reshape(E.a(H),sz);  W.hU = reshape(E.u(H),sz);
W.hX = reshape(E.x(H),sz);
% leader 1 at each past instant (whoever it was at that instant)
ld   = reshape(L.lead(H),sz);  g = ld>0;
W.hG = cfg.maxGap*ones(sz); W.hDV = zeros(sz); W.hLA = zeros(sz);
gp   = E.y(ld(g))-S.len(ld(g))-E.y(H(g));
W.hG(g)  = min(max(gp,0),cfg.maxGap);
W.hDV(g) = E.v(ld(g))-E.v(H(g));
W.hLA(g) = E.a(ld(g));
far  = W.hG>=cfg.maxGap;  W.hDV(far)=0;  W.hLA(far)=0;
W.hHas = double(~far);
end
