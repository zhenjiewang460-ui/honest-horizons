function V = hf2Events(j,c,k0)
%HF2EVENTS  Jolts of one run, one row each. Written with AI (Claude).
%   J jerk, C candidates, K0 first valid sample (default 1).
%   Columns: 1 onset (|j| first above c.jJ)   2, 3 first and last sample that belong to the jolt
%            4 peak   5 duration [s], samples with |j| >= half the peak   6 direction (sign at the peak)
%            7 pause since the previous jolt, or since K0 [s]   8 one if there is a previous jolt
%   Samples of at least half the peak belong to it as long as pauses are not longer than c.sep. The
%   duration therefore does not change if the whole jolt is scaled. Known c.sep after the jolt.
if nargin<3, k0 = 1; end
s = abs(j(:)); s(1:k0-1) = 0; E = hfEpisodes(s>c.jJ,c.Ts,c.sep,0); n = size(E,1); V = zeros(n,8); last = k0-1;
for i = 1:n
    [p,q] = max(s(E(i,1):E(i,2))); a = E(i,1); b = E(i,2); stop = numel(s); if i<n, stop = E(i+1,1)-1; end
    H = hfEpisodes(s(last+1:stop)>=p/2,c.Ts,c.sep,0)+last; q = E(i,1)+q-1; H = H(H(:,1)<=q & H(:,2)>=q,:);
    d = sum(s(H(1):H(2))>=p/2)*c.Ts; a = min(a,H(1)); b = max(b,H(2));
    V(i,:) = [E(i,1) a b p d sign(j(q)) (a-1-last)*c.Ts i>1]; last = b;
end
end
