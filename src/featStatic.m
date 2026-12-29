function [Z,names] = featStatic(W,cfg,K)
%FEATSTATIC  Scene features at t0. K limits the number of visible leaders; it may
%   be a scalar or a column with one value per window.
%   Missing vehicles are encoded as "far away, same speed" plus a zero flag.
if nargin<3, K = cfg.K; end
m = numel(W.v0); Z = []; names = {};
cum = W.lY; dv = bsxfun(@minus,W.lV,W.v0); a = W.lA; 
ln  = cumsum(W.lLen,2);
for k = 1:cfg.K
    has = ~isnan(cum(:,k)) & k<=K;
    g = min(cum(:,k)-ln(:,k),k*60); g(~has) = k*60;
    d = dv(:,k); d(~has) = 0;  q = a(:,k); q(~has) = 0;
    Z = [Z double(has) g d q]; %#ok<AGROW>
    names = [names {sprintf('has%d',k),sprintf('gap%d',k),sprintf('dv%d',k),sprintf('a%d',k)}]; %#ok<AGROW>
end
hf = ~isnan(W.fGap); fg = min(W.fGap,60); fg(~hf)=60; fv = W.fV-W.v0; fv(~hf)=0;
hl = ~isnan(W.vL); vl = W.vL-W.v0; vl(~hl)=0;
hr = ~isnan(W.vR); vr = W.vR-W.v0; vr(~hr)=0;
Z = [Z double(hf) fg fv double(hl) vl double(hr) vr W.len ones(m,1)*0];
names = [names {'hasF','gapF','dvF','hasL','dvL','hasR','dvR','len','pad'}];
end
