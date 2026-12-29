function set_param(p,varargin)
g = mockGraph(); if strcmp(p,g.mdl), return, end
k = find(cellfun(@(b) strcmp(b.path,p),g.blk)); assert(numel(k)==1,'no block %s',p);
for i = 1:2:numel(varargin)
    if strcmp(varargin{i},'Name')
        q = [fileparts(p) '/' varargin{i+1}];
        if strcmp(q,p), continue, end
        assert(~any(cellfun(@(b) strcmp(b.path,q),g.blk)),'duplicate block %s',q);
        g.blk{k}.path = q;
        for j = 1:numel(g.lines), for c = [1 3], if strcmp(g.lines{j}{c},p), g.lines{j}{c} = q; end, end, end
    else, g.blk{k}.p.(varargin{i}) = varargin{i+1}; end
end
mockGraph(g);
end
