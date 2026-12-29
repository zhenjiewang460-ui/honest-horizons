function n = setPortSizes(b)
% Records which ports are declared (see traceSizes and dryrun_model).
T = portSizes(); t = T(strcmp({T.block},b(find(b=='/',1)+1:end))); assert(isscalar(t));
w = [t.in;t.out]; w = w(cellfun(@(d,s) s && prod(d)>1,w(:,2),w(:,3)),1); n = numel(w); set_param(b,'declared',w');
end
