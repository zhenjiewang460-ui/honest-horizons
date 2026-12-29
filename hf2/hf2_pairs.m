function O = hf2_pairs()
%HF2_PAIRS  Table of the invented pairs: measures of V2.4-HF next to A (parts M and M*S) and B.
c = hf2Candidates(); T = hf2Pairs(); [~,nm] = hfMetrics(1,c.Ts,c); O = zeros(numel(T),5);
f = fopen(fullfile(projectRoot(),'hf2','results','pairs.csv'),'w');
fprintf(f,'signal,scope'); fprintf(f,',%s',nm{:}); fprintf(f,',A: sum of M,A: sum of M*S,mean S,B: sum\n');
for i = 1:numel(T)
    j = T(i).j; m = hfMetrics(j,c.Ts,c); V = hf2Events(j,c); [M,S] = hf2Startle(j,V,c); B = hf2Recurrence(V,c); k = true(size(M)); s = 'all jolts';
    if ~isnan(T(i).target), k = V(:,1)*c.Ts>T(i).target & V(:,1)*c.Ts<T(i).target+2; s = 'target jolt'; end
    O(i,:) = [m(1) sum(M(k)) sum(M(k).*S(k)) mean(S(k)) sum(B(k))];
    fprintf(f,'"%s",%s',T(i).name,s); fprintf(f,',%.4f',m,O(i,2:5)); fprintf(f,'\n');
    fprintf('%-31s %-11s rms %.3f p99 %.2f jolts %d | M %.3f  M*S %.3f  S %.3f | B %.3f\n',T(i).name,s,m([1 8]),size(V,1),O(i,2:5));
end
fclose(f);
end
