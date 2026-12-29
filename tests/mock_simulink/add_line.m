function add_line(sys,a,b,varargin)
g = mockGraph(); [ab,an] = splitPort(sys,a); [bb,bn] = splitPort(sys,b);
for q = {ab,bb}, assert(any(cellfun(@(x) strcmp(x.path,q{1}),g.blk)),'line to missing block %s',q{1}); end
for i = 1:numel(g.lines)
    assert(~(strcmp(g.lines{i}{3},bb) && g.lines{i}{4}==bn),'input %s:%d connected twice',bb,bn);
end
g.lines{end+1} = {ab,an,bb,bn}; mockGraph(g);
end
