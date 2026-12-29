function P = trainPipeline(Tr,TrN,Ca,cfg,opt)
%TRAINPIPELINE  Point model + error-scale model + conformal calibration.
%   Tr  training windows, TrN the same windows with noisy measurements ([] = off)
%   Ca  calibration windows (vehicles that are not in Tr)
%   opt.maskK  true: every training window sees a random number (0..4) of leaders,
%              so that ONE model works for any sensor range or V2X coverage.
%   opt.seed   random seed of the network
hhSeed(cfg.seed+opt.seed);
W = Tr; if ~isempty(TrN), W = joinWindows(Tr,TrN); end
n = numel(W.veh);
M.kind = 'gru'; M.K = cfg.K; M.seed = opt.seed; Mt = M;
if opt.maskK
    Kr = floor(rand(n,1)*7); Kr(Kr>4) = 4;         % 3/7 of the windows keep all four
    Mt.K = Kr;
end
g = gruOptions(opt.seed); if ~isempty(TrN), g.epochs = ceil(g.epochs*0.6); end
[Q,Z] = gruInputs(Mt,W,cfg);
M.G = gruTrain(Q,Z,[W.Y-predictCV(W,cfg) W.X],g);
P.M = M;
% ---- scale model: fitted on one half of the calibration vehicles, quantiles on
%      the other half (the network has seen neither)
v = unique(Ca.veh); hhSeed(cfg.seed+77); v = v(randperm(numel(v)));
h1 = ismember(Ca.veh,v(1:floor(end/2)));
Kc = floor(rand(numel(Ca.veh),1)*7); Kc(Kc>4) = 4; if ~opt.maskK, Kc(:) = cfg.K; end
[E,Zc,gc] = pipelineErrors(P,Ca,cfg,Kc);
P.U = scaleFit(Zc(h1,:),E(h1,:),gc(h1));
s = scalePredict(P.U,Zc,gc); R = abs(E)./s;
P.q  = conformalQuantile(R(~h1,:),cfg.alpha,Ca.veh(~h1));
for k = 1:5
    i = ~h1 & gc==k;
    P.qReg(k,:) = conformalQuantile(R(i,:),cfg.alpha,Ca.veh(i));
end
P.qAbs = conformalQuantile(abs(E(~h1,:)),cfg.alpha,Ca.veh(~h1));   % constant width
end
