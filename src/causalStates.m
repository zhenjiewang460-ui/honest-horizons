function E = causalStates(S,cfg)
%CAUSALSTATES  Filtered state of every vehicle-frame from PAST samples only.
%   E.y, E.v, E.a  longitudinal position, speed, acceleration
%   E.x, E.u       lateral position and speed
%   The value in row i depends on rows of the same segment up to i and on
%   nothing later (verified by a perturbation test in tests/run_tests.m).
n     = numel(S.y);
first = find([true; diff(S.seg)~=0]);
len   = diff([first; n+1]);
nmax  = max(len);
Gy    = kfGains(cfg.Ts,cfg.kf.sigJerk,cfg.kf.sigPos,nmax,3);
Gx    = kfGains(cfg.Ts,cfg.kf.sigLatA,cfg.kf.sigLat,nmax,2);
T     = cfg.Ts;
E.y = zeros(n,1); E.v = E.y; E.a = E.y; E.x = E.y; E.u = E.y;

% start value for speed: difference of the first two samples would look one
% frame ahead, so the filter starts from the lane-independent prior 12 m/s.
y = S.y(first); v = 12*ones(size(y)); a = zeros(size(y));
x = S.x(first); u = zeros(size(y));
E.y(first)=y; E.v(first)=v; E.a(first)=a; E.x(first)=x; E.u(first)=u;
for k = 2:nmax
    act = len>=k;
    i   = first(act)+k-1;
    yp  = y(act)+T*v(act)+T^2/2*a(act);  vp = v(act)+T*a(act);  ap = a(act);
    e   = S.y(i)-yp;
    y(act)=yp+Gy(1,k)*e;  v(act)=vp+Gy(2,k)*e;  a(act)=ap+Gy(3,k)*e;
    xp  = x(act)+T*u(act);  ex = S.x(i)-xp;
    x(act)=xp+Gx(1,k)*ex;  u(act)=u(act)+Gx(2,k)*ex;
    E.y(i)=y(act); E.v(i)=v(act); E.a(i)=a(act); E.x(i)=x(act); E.u(i)=u(act);
end
E.age = (1:n)' - first(S.seg) + 1;          % samples since birth
end
