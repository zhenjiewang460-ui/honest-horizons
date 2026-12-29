function [half,Q] = onlineConformal(s,R,t0,q0,alpha,gam,cfg,key)
%ONLINECONFORMAL  Quantile tracking with physically delayed feedback.
%   s   error scale (windows x horizons), R scores |error|/s, t0 issue times.
%   q0  start value from the calibration set (1 x horizons, or per KEY).
%   At time t only errors of forecasts issued at t-h or earlier can be known,
%   because their outcome lies h seconds after issue. Updating immediately, as
%   many offline evaluations do, would again be a leak from the future.
%   KEY (optional) runs one tracker per group, e.g. per regime.
n = size(R,1); nh = size(R,2);
if nargin<8 || isempty(key), key = ones(n,1); end
nk = max(key); if size(q0,1)==1, q0 = q0(ones(nk,1),:); end
lq = log(q0); half = zeros(n,nh); ts = unique(t0); Q = zeros(numel(ts),nh);
idx = cell(numel(ts),1); for i = 1:numel(ts), idx{i} = find(t0==ts(i)); end
for i = 1:numel(ts)
    for j = 1:nh                                   % feedback that has matured
        tk = ts(i)-ceil(cfg.h(j)-1e-9);            % origins lie on a 1 s grid
        o = find(ts==tk); if isempty(o), continue, end
        r = idx{o};
        for k = 1:nk
            m = r(key(r)==k); if isempty(m), continue, end
            err = mean(R(m,j)>Q0(o,j,k));
            lq(k,j) = lq(k,j)+gam*(err-alpha)*min(1,numel(m)/10);
        end
    end
    r = idx{i};
    for k = 1:nk, Q0(i,:,k) = exp(lq(k,:)); end %#ok<AGROW>
    half(r,:) = s(r,:).*exp(lq(key(r),:));
    Q(i,:) = mean(exp(lq),1);
end
end
