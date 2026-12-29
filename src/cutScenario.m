function sc = cutScenario(sc,n)
%CUTSCENARIO  Keep the first N samples.
n = min(n,sc.n); f = fieldnames(sc); m = sc.n;
for i = 1:numel(f), if size(sc.(f{i}),1)==m && m>1, sc.(f{i}) = sc.(f{i})(1:n,:); end, end
sc.n = n;
end
