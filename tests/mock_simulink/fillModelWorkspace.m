function fillModelWorkspace(mdl,V)
g = mockGraph(); assert(strcmp(g.mdl,mdl)); g.ws = V; mockGraph(g);
end
