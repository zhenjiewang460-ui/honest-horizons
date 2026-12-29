function B = hf2Recurrence(V,c)
%HF2RECURRENCE  Mechanism B: has the same kind of jolt happened before? 0 for the first one.
%   U = how much a jolt is a new incident: 1 for the first, near 0 right after another jolt, 0.95
%   after a pause of c.Tb. B(k) = U(k) * sum over earlier i of U(i) * likeness * exp(-pause/c.tau).
%   It uses times, directions and the ratio of peaks only, not the size and not the shaking between.
%   A stand-in for "it happened again". Not a scale of worry, not a probability of a fault, not a
%   diagnosis. Written with AI (Claude) from the author's answers Q8 and Q9.
n = size(V,1); B = zeros(n,1); U = ones(n,1); if c.Tb>0, U = 1-20.^(-V(:,7)/c.Tb); U(V(:,8)==0) = 1; end
for k = 2:n, for i = 1:k-1
    D = (V(k,2)-V(i,3)-1)*c.Ts; q = 1;
    if c.kind>0, q = double(V(k,6)==V(i,6)); end
    if c.kind>1, q = q*min(V([i k],4))/max(V([i k],4)); end
    B(k) = B(k)+U(k)*U(i)*q*exp(-D/c.tau);
end, end
end
