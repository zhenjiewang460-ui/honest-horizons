function P = predictWave(W,cfg,p)
%PREDICTWAVE  Look-ahead forecast from Newell's simplified car-following model.
%   Newell (2002): a follower repeats its leader's trajectory, delayed by tau and
%   shifted back by a spacing d,       y_i(t+tau) = y_(i+1)(t) - d_i .
%   Chained over k vehicles, and with the unknown spacings eliminated by taking
%   the difference between two instants, this becomes a statement about
%   displacements that needs no spacing parameter at all:
%
%      y_0(t0+h) - y_0(t0) = y_k(t0+h-k*tau) - y_k(t0-k*tau)
%
%   For h <= k*tau the right-hand side is already OBSERVED: the traffic ahead
%   contains the subject's near future. Speeds travel upstream as a wave.
%
%   p.tau  wave delay per vehicle [s]
%   p.w    weight of the wave term, 0..1, scalar or one per horizon
%   p.K    number of leaders that may be used (sensor or V2V range)
%   With fewer visible leaders the most distant one is extrapolated at constant
%   speed; without a leader the forecast is constant velocity.
m  = numel(W.v0); nh = cfg.nHor; nL = cfg.nLeadHist;
K  = min(p.K,cfg.K);  dt = cfg.Ts*cfg.dec;  tMin = -(nL-1)*dt;
cv = W.v0*cfg.h;  P = cv;
if K==0, return, end
base = nan(m,K);
for k = 1:K, base(:,k) = leadAt(k,-k*p.tau); end
for j = 1:nh
    h  = cfg.h(j);  kNeed = min(ceil(h/p.tau-1e-9),K);
    wv = cv(:,j);  done = false(m,1);
    for k = kNeed:-1:1                    % most distant usable leader first
        g = ~done & ~isnan(base(:,k));
        if ~any(g), continue, end
        yk = leadAt(k,h-k*p.tau);
        g  = g & ~isnan(yk);
        wv(g) = yk(g)-base(g,k);  done = done | g;
    end
    w = p.w(min(j,numel(p.w)));
    P(:,j) = (1-w)*cv(:,j)+w*max(wv,0);
end

    function y = leadAt(k,s)
        % leader k at time t0+s; linear interpolation, constant-speed beyond t0
        if s>=0
            y = W.lY(:,k)+W.lV(:,k)*s;  return
        end
        u = (max(s,tMin)-tMin)/dt;  a = min(floor(u),nL-2);  f = u-a;
        c = (k-1)*nL+a+1;
        y = double(W.lH(:,c))*(1-f)+double(W.lH(:,c+1))*f;
    end
end
