function z = sgSmooth(y,seg,win)
%SGSMOOTH  Zero-phase quadratic Savitzky-Golay filter, applied per segment.
%   NON-CAUSAL BY DESIGN: use for forecast TARGETS, or deliberately as the
%   "leaky" pre-processing condition of the audit. Never for honest inputs.
m = (win-1)/2;
k = (-m:m)';
c = [ones(win,1) k k.^2];
w = [1 0 0]/(c'*c)*c';                      % centre weights (symmetric)
z = conv(y,w(:),'same');
% rows closer than m samples to a segment border keep the raw value
n     = numel(y);
first = find([true; diff(seg)~=0]);
last  = [first(2:end)-1; n];
pos   = (1:n)';
near  = pos-first(seg)<m | last(seg)-pos<m;
z(near) = y(near);
end
