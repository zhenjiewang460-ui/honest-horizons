function P = predictCA(W,cfg,p)
%PREDICTCA  Acceleration that decays exponentially with time constant P.tau;
%   speed is not allowed to become negative.
v = W.v0; a = W.a0; dt = cfg.Ts*cfg.dec; s = zeros(size(v));
P = zeros(numel(v),cfg.nHor);
for k = 1:cfg.nHor
    vn = max(v+a*dt,0); s = s+(v+vn)/2*dt; v = vn; a = a*exp(-dt/p.tau);
    P(:,k) = s;
end
end
