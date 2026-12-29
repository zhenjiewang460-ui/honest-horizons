function [M,S,G,K,m] = hf2Startle(j,V,c)
%HF2STARTLE  Mechanism A: size of each jolt and its contrast to the ride before it.
%   M size of the jolt (peak first, duration second), S = G*K context from 0 to 1.
%   A = M.*(1+g*S) with an UNKNOWN factor g. The function therefore returns M and S, not A.
%   S uses samples before the jolt only. A stand-in, not a scale of fright. Written with AI (Claude)
%   from the author's answers Q1 to Q5.
s = abs(j(:)); n = size(V,1); m = zeros(n,1); T = V(:,7);
for i = 1:n
    w = round(min(T(i),c.T10)/c.Ts); if w>0, m(i) = mean(s(V(i,2)-(1:w))); end      % shaking just before
end
if c.calmStart, T(V(:,8)==0) = 1e6; end
G = c.curve(T/c.T10); K = max(0,1-m/c.jc); S = G.*K; M = V(:,4)/c.jJ.*V(:,5).^c.beta;
end
