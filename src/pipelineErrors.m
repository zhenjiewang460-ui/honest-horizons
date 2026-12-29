function [E,Z,g,P,PX] = pipelineErrors(P0,W,cfg,K)
%PIPELINEERRORS  Forecast errors, scale features and regimes for given windows.
%   K: number of visible leaders (scalar or one per window).
if nargin<4, K = cfg.K; end
M = P0.M; M.K = K; [P,PX] = applyModel(M,W,cfg);
E = P-W.Y; Z = featStatic(W,cfg,K); g = regimeOf(W);
b = K==0; if isscalar(b), b = b(ones(size(g))); end
g(b) = 1;                                     % without a leader: "free"
end
