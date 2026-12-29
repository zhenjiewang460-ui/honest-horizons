function Q = blankLeader(Q,K,cfg)
%BLANKLEADER  Remove every trace of the first leader where K = 0.
%   Channels 5..8 of FEATSEQ describe leader 1. Forgetting them made an early
%   "no leader" ridge model as good as the one-leader model; the unit test
%   tBlank guards against that.
b = K==0; if isscalar(b), b = b(ones(size(Q,1),1)); end
Q(b,:,5) = cfg.maxGap; Q(b,:,6:8) = 0;
end
