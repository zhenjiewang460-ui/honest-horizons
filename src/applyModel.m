function [P,PX] = applyModel(M,W,cfg)
%APPLYMODEL  Longitudinal (P) and lateral (PX) displacement forecasts [m].
%   Models without a lateral part predict "keep the lateral position".
P = predictCV(W,cfg); PX = zeros(size(P)); n = cfg.nHor;
switch M.kind
    case 'cv'
    case 'ca',   P = predictCA(W,cfg,M.p);
    case 'idm',  P = predictIDM(W,cfg,M.p);
    case 'wave', P = predictWave(W,cfg,M.p);
    case 'knn',  D = knnPredict(M.Z,M.Y,featFlat(W,cfg,M.K),M.k); P = P+D(:,1:n); PX = D(:,n+(1:n));
    case 'ridge',D = ridgePredict(M.R,featFlat(W,cfg,M.K));       P = P+D(:,1:n); PX = D(:,n+(1:n));
    otherwise
        [Q,Z] = gruInputs(M,W,cfg);
        D = gruPredict(M.G,Q,Z); P = P+D(:,1:n); PX = D(:,n+(1:n));
end
if any(strcmp(M.kind,{'knn','ridge','gru','hybrid'})), P = max(P,0); end   % vehicles do not reverse
end
