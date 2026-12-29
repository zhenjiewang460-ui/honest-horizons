function g = mockGraph(g0)
persistent G
if nargin>0, G = g0; end
if isempty(G), G = struct('blk',{{}},'lines',{{}},'mdl','','ws',[]); end
g = G;
end
