function Z = featFlat(W,cfg,K)
%FEATFLAT  Flat design matrix for ridge regression and nearest neighbours:
%   five history taps, scene features, and a few physically motivated products.
if nargin<3, K = cfg.K; end
Q = blankLeader(featSeq(W),K,cfg); tap = [1 6 11 14 16];
Z = reshape(Q(:,tap,:),size(Q,1),[]);
[S0,~] = featStatic(W,cfg,K);
Z = [Z S0(:,1:end-1)];
v = W.v0; g1 = S0(:,2); d1 = S0(:,3); has = S0(:,1);
tg = min(g1./max(v,1),6);
Z = [Z has.*tg has.*max(-d1,0).*v./max(g1,2) has.*d1./max(g1,2) v.^2/20 min(v,5) max(v-15,0)];
end
