function Q = featSeq(W)
%FEATSEQ  History tensor, windows x time x features (oldest sample first).
%   Lateral position is expressed relative to its value at t0.
hx = bsxfun(@minus,W.hX,W.x0);
Q  = cat(3,W.hV,W.hA,W.hU,hx,W.hG,W.hDV,W.hLA,W.hHas);
end
