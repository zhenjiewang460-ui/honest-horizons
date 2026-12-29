function author_run()
%AUTHOR_RUN  Apply AUTHORJOLTCONTRAST to all stored runs and compare the controllers.
%   Answers one question: are the jolts of one controller not only more or fewer, but also more
%   abrupt? Writes hf/author/author_result.csv. It does not judge your definition.
%   Written with AI (Claude).
assert(author_test(),'HF:authorOpen','author_test must pass first');
c = hfCandidates(); [X,g] = hfLoad('none'); cn = {'reactive','preview, accepted','preview, guard off'}; G = {'B, development',1;'US-101, C and C2',[2 3];'I-80',4:6};
f = fopen(fullfile(projectRoot(),'hf','author','author_result.csv'),'w'); fprintf(f,'group,controller,jolts,median,lower quartile,upper quartile,largest\n'); fprintf('%-20s %-20s %6s %8s %8s %8s %8s\n','group','controller','jolts','median','q25','q75','max');
for a = 1:3, for k = 1:3, q = [];
    for i = find(ismember(g(:,1),G{a,2}) & g(:,2)==k)', j = hfJerk(double(X{i}.a),c.Ts); s = abs(j); s(1:c.warm-1) = 0; E = hfEpisodes(s>c.jJ,c.Ts,c.sep,0); q = [q;authorJoltContrast(j,c.Ts,E(:,1))]; end %#ok<AGROW>
    q = sort(q(isfinite(q))); if isempty(q), q = NaN; end, v = q(max(1,ceil([0.5 0.25 0.75 1]*numel(q)))); fprintf('%-20s %-20s %6d %8.2f %8.2f %8.2f %8.2f\n',G{a,1},cn{k},numel(q),v); fprintf(f,'"%s","%s",%d,%.3f,%.3f,%.3f,%.3f\n',G{a,1},cn{k},numel(q),v);
end, end
fclose(f);
end
