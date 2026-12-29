function sc = makeScenario(S,E,L,yref,veh,cfg,flt)
%MAKESCENARIO  Log-replay scenario: an ego car follows one recorded vehicle.
%   The recorded vehicle does not react to the ego car. That is legitimate here
%   because the ego car is BEHIND it; a leader does not react to its follower in
%   any of the car-following models used in this project.
%   FLT: .sigma position noise [m], .drop probability per second that leaders
%   2..4 vanish for one second (V2X loss), .delay sensor latency [samples]
if nargin<7, flt = struct('sigma',0,'drop',0,'delay',0); end
r = find(S.veh==veh); n = numel(r);
sc.n = n; sc.veh = veh;
meas = zeros(n,6); id = zeros(n,5); len = zeros(n,5);
meas(:,1) = S.y(r); meas(:,6) = S.x(r); id(:,1) = S.veh(r); len(:,1) = S.len(r);
q = r;
for k = 1:4
    g = q>0; nx = zeros(n,1); nx(g) = L.lead(q(g)); g = nx>0;
    meas(g,k+1) = S.y(nx(g)); id(g,k+1) = S.veh(nx(g)); len(g,k+1) = S.len(nx(g)); q = nx;
end
hl = isfinite(L.vL(r)); hr = isfinite(L.vR(r)); vl = L.vL(r); vr = L.vR(r); vl(~hl)=0; vr(~hr)=0;
sc.adj = [vl double(hl) vr double(hr)];
sc.len = len; sc.truth = yref(r);
hhSeed(cfg.seed+veh);
sc.noise = [flt.sigma*randn(n,5) 0.3*flt.sigma*randn(n,1)];
sc.mask = ones(n,5);
if flt.drop>0
    off = rand(ceil(n/10),1)<flt.drop; off = reshape(repmat(off',10,1),[],1); sc.mask(off(1:n),3:5) = 0;
end
sc.raw = meas; sc.rawId = id; sc.delay = flt.delay;
% what the estimator receives, computed exactly like the Sensor Faults subsystem
m = meas+sc.noise; i = id.*sc.mask; d = flt.delay;
sc.meas = [zeros(d,6); m(1:n-d,:)]; sc.id = [zeros(d,5); i(1:n-d,:)];
sc.v0 = (yref(r(6))-yref(r(1)))/0.5;
sc.s0 = sc.truth(1)-len(1,1)-(2+1.5*sc.v0);       % ego starts at its nominal gap
sc.ownE = [E.y(r) E.v(r) E.a(r)];                 % batch filter, for unit tests
end
