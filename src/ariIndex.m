function a = ariIndex(x,y)
%ARIINDEX  Adjusted Rand index of two labelings (0: chance, 1: identical).
T = accumarray([x(:) y(:)],1); c2 = @(n) sum(n(:).*(n(:)-1)/2);
n = numel(x); s = c2(T); a1 = c2(sum(T,1)); b1 = c2(sum(T,2)); e = a1*b1/(n*(n-1)/2);
a = (s-e)/((a1+b1)/2-e);
end
