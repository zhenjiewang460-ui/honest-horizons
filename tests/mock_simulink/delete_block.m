function delete_block(p)
g = mockGraph(); k = cellfun(@(b) strcmp(b.path,p),g.blk); assert(sum(k)==1); g.blk(k) = []; mockGraph(g);
end
