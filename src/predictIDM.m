function P = predictIDM(W,cfg,p)
%PREDICTIDM  Platoon rollout with the Intelligent Driver Model (Treiber 2000).
%   The subject and its visible leaders are all simulated; the most downstream
%   visible vehicle keeps a constant speed. p = [v0 T s0 a b].
K  = cfg.K; m = numel(W.v0); dt = cfg.Ts*cfg.dec;
y  = [zeros(m,1) W.lY];  v = [W.v0 W.lV];
ln = [W.len W.lLen];
P  = zeros(m,cfg.nHor);
for k = 1:cfg.nHor
    s   = y(:,2:K+1)-ln(:,2:K+1)-y(:,1:K);
    dv  = v(:,1:K)-v(:,2:K+1);
    has = ~isnan(s);
    ss  = p(3)+max(v(:,1:K)*p(2)+v(:,1:K).*dv/(2*sqrt(p(4)*p(5))),0);
    in  = (ss./max(s,0.5)).^2;  in(~has) = 0;
    acc = p(4)*(1-(v(:,1:K)/p(1)).^4-in);
    acc = min(max(acc,-8),4);
    acc(~has) = 0;                       % no leader known: keep the speed
    vn  = [max(v(:,1:K)+acc*dt,0) v(:,K+1)];
    y   = y+(v+vn)/2*dt;  v = vn;
    P(:,k) = y(:,1);
end
end
