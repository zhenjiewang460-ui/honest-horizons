function r = regimeOf(W)
%REGIMEOF  Traffic regime at t0 from causal states only.
%   1 free, 2 braking, 3 accelerating, 4 slow congested, 5 steady following
gap = W.lY(:,1)-W.lLen(:,1);
tg  = gap./max(W.v0,1);
r   = 5*ones(numel(W.v0),1);
r(W.v0<5)               = 4;
r(W.a0> 0.5)            = 3;
r(W.a0<-0.5)            = 2;
r(isnan(gap) | tg>3.5)  = 1;
end
