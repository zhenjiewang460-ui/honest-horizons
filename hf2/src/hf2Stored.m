function [R,g] = hf2Stored(c)
%HF2STORED  A and B for every stored closed-loop run of V2.4-HF (recorded traffic, not changed).
%   R(i): jerk J, events V, size M, context S, recurrence B, minutes T, the 12 measures of V2.4-HF H.
%   G(i,:) = [block controller car], as in HFLOAD.
[X,g] = hfLoad('none'); R = struct('j',{},'V',{},'M',{},'S',{},'B',{},'T',{},'H',{},'fault',{});
for i = 1:numel(X)
    j = hfJerk(double(X{i}.a),c.Ts); r.j = j; r.V = hf2Events(j,c,c.warm); [r.M,r.S] = hf2Startle(j,r.V,c); r.B = hf2Recurrence(r.V,c);
    k = j(c.warm:end); r.T = numel(k)*c.Ts/60; r.H = hfMetrics(k,c.Ts,c); r.fault = any(X{i}.fault); R(i) = r;
end
end
