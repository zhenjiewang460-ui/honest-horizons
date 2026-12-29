function d = centralDiff(y,seg,T)
%CENTRALDIFF  Symmetric (hence non-causal) derivative within a segment.
n = numel(y); d = zeros(n,1);
d(2:n-1) = (y(3:n)-y(1:n-2))/(2*T);
b = [true; diff(seg)~=0]; e = [b(2:end); true];
i = find(b & ~e); d(i) = (y(i+1)-y(i))/T;
i = find(e & ~b); d(i) = (y(i)-y(i-1))/T;
d(b & e) = 0;
end
