function delete_line(sys,a,b)
g = mockGraph(); [ab,an] = splitPort(sys,a); [bb,bn] = splitPort(sys,b);
k = cellfun(@(l) strcmp(l{1},ab)&&l{2}==an&&strcmp(l{3},bb)&&l{4}==bn,g.lines); assert(sum(k)==1); g.lines(k) = []; mockGraph(g);
end
