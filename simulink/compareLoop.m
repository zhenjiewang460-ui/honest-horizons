function [d,txt] = compareLoop(out,R,tol)
%COMPARELOOP  Largest deviation between logged model signals and the reference loop.
%   D has one value per signal, in causal order: estimator state, forecast, interval,
%   command, speed, gap. TXT names the first sample that exceeds TOL and the first signal
%   in causal order that deviates there, which is where to start looking.
if nargin<3, tol = 1e-6; end
S = {'estimator state','log_X',R.X;'forecast','log_p',R.p;'interval','log_half',R.half;'command','log_cmd',R.cmd;'speed','log_v',R.v;'gap','log_gap',R.gap};
n = numel(R.gap); d = zeros(1,6); first = inf(1,6);
for i = 1:6
    x = out.(S{i,2}); w = size(S{i,3},2);
    assert(numel(x)==w*n,'%s: %d values logged, %d expected. Check StopTime and sample time.',S{i,2},numel(x),w*n);
    if ~(size(x,1)==n && size(x,2)==w), x = reshape(x,w,[])'; end      % 1-by-w-by-n to n-by-w
    e = max(abs(double(x)-S{i,3}),[],2); e(~isfinite(e)) = inf; d(i) = max(e);
    k = find(e>tol,1); if ~isempty(k), first(i) = k; end
end
if all(isinf(first)), txt = 'no deviation';
else, k = min(first); i = find(first==k,1); txt = sprintf('first deviation at sample %d in "%s"',k,S{i,1}); end
end
