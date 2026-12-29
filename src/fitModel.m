function M = fitModel(kind,W,cfg,K,seed)
%FITMODEL  Common interface to every forecaster.
%   KIND: 'cv','ca','idm','wave','knn','ridge','gru','hybrid'
%   K   : number of leaders the model may look at (0 = subject only)
if nargin<4, K = cfg.K; end
if nargin<5, seed = 1; end
M.kind = kind; M.K = K; M.seed = seed;
C = predictCV(W,cfg);
switch kind
    case 'cv'
    case 'ca'
        best = inf;
        for tau = [0.2 0.3 0.5 0.8 1.2]
            q.tau = tau; e = scoreRmse(predictCA(W,cfg,q),W.Y,cfg);
            if e(6)<best, best = e(6); M.p = q; end
        end
    case 'idm'
        M.p = fitIDM(W,cfg,2000);
    case 'wave'
        M.p = fitWave(subWindows(W,1:3:numel(W.veh)),cfg,K);
    case 'knn'
        M.Z = featFlat(W,cfg,K); M.Y = [W.Y-C W.X]; M.k = 10;
    case 'ridge'
        M.R = ridgeFit(featFlat(W,cfg,K),[W.Y-C W.X],1e-3);
    case {'gru','hybrid'}
        if strcmp(kind,'hybrid')
            for k = 1:max(K,1), M.p{k} = fitWave(subWindows(W,1:3:numel(W.veh)),cfg,min(k,K)); end
        end
        [Q,Z] = gruInputs(M,W,cfg);
        M.G = gruTrain(Q,Z,[W.Y-C W.X],gruOptions(seed));
    otherwise
        error('unknown model kind %s',kind);
end
end
