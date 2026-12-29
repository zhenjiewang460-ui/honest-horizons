function [n,lead] = hfJudge(w,e,L,H,c,last)
%HFJUDGE  Compare warnings W with the first samples E of the jolts of the same run.
%   A jolt belongs to a warning if it begins later than L and at most H+c.tol after it.
%   N = [jolts scored, jolts warned, warnings, right warnings, late warnings, minutes]
%   LEAD = time from the first valid warning to each warned jolt [s].
a = round(L/c.Ts); b = round((H+c.tol)/c.Ts); w = w(:)'; e = e(:); s = e(e>=c.warm+b & e<=last+a); lead = [];
for i = 1:numel(s), k = w(w<s(i)-a & w>=s(i)-b); if ~isempty(k), lead(end+1,1) = (s(i)-k(1))*c.Ts; end, end %#ok<AGROW>
r = false(size(w)); q = r; for i = 1:numel(w), r(i) = any(e>w(i)+a & e<=w(i)+b); q(i) = ~r(i) && any(e>w(i) & e<=w(i)+a); end
n = [numel(s) numel(lead) numel(w) sum(r) sum(q) (last-c.warm+1)*c.Ts/60];
end
