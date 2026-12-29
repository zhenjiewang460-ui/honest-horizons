function hf_twins()
%HF_TWINS  Table of the descriptors for the synthetic pairs of HFTWINS.
c = hfCandidates(); T = hfTwins(); [~,nm] = hfMetrics(1,c.Ts,c); f = fopen(fullfile(projectRoot(),'hf','results','twins.csv'),'w'); fprintf(f,'signal'); fprintf(f,',%s',nm{:}); fprintf(f,',mean |j|\n');
for i = 1:numel(T), m = hfMetrics(T(i).j,c.Ts,c); fprintf(f,'"%s"',T(i).name); fprintf(f,',%.4f',m); fprintf(f,',%.4f\n',mean(abs(T(i).j))); fprintf('%-24s rms %.3f share %.2f longest %5.1f p99 %.2f peak %.2f jolts %.0f 4th %.2f mean %.3f\n',T(i).name,m([1 2 3 8 9 10 12]),mean(abs(T(i).j))); end
fclose(f);
end
