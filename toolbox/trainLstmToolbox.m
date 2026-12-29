function R = trainLstmToolbox(seed,epochs)
%TRAINLSTMTOOLBOX  The same forecasting task with Deep Learning Toolbox.
%   R = TRAINLSTMTOOLBOX() trains an LSTM with TRAINNET and MINIBATCHPREDICT (R2024a or later) on
%   block A and scores it on block B, with exactly the inputs, targets and split
%   of the base-MATLAB GRU. Purpose: an independent toolbox reference for the
%   hand-written network, and a faster GPU-capable path for larger data.
%
%   STATUS: written against the documentation, NOT yet executed (no licence was
%   available during development). See docs/ACCEPTANCE_TESTS.md, item T5.
if nargin<1, seed = 1; end
if nargin<2, epochs = 12; end
assert(exist('trainnet','file')>0 && exist('minibatchpredict','file')>0,'Deep Learning Toolbox R2024a or later is required.');
cfg = hhConfig(); rng(seed);
A = loadWindows('A',cfg); B = loadWindows('B',cfg);
[X,T,nrm] = toArrays(A,cfg,[]); XB = toArrays(B,cfg,nrm);

layers = [ sequenceInputLayer(size(X,2),'Normalization','none','Name','in')
           lstmLayer(64,'OutputMode','last','Name','lstm')
           fullyConnectedLayer(64,'Name','fc1')
           tanhLayer('Name','tanh')
           fullyConnectedLayer(2*cfg.nHor,'Name','out') ];
opts = trainingOptions('adam','MaxEpochs',epochs,'MiniBatchSize',256, ...
    'InitialLearnRate',2e-3,'LearnRateSchedule','piecewise','LearnRateDropPeriod',4,'LearnRateDropFactor',0.4, ...
    'GradientThreshold',1,'Shuffle','every-epoch','InputDataFormats','TCB','TargetDataFormats','BC', ...
    'Plots','none','Verbose',true);
net = trainnet(X,T,dlnetwork(layers),'mse',opts);
P  = minibatchpredict(net,XB,'InputDataFormats','TCB');
P  = double(P).*nrm.ys+nrm.ym;
R.net = net; R.rmse = scoreRmse(P(:,1:cfg.nHor)+predictCV(B,cfg),B.Y,cfg);
fprintf('Toolbox LSTM, block B: %s  (1..5 s, mean) [m]\n',sprintf('%6.2f',R.rmse));
end

function [X,T,nrm] = toArrays(W,cfg,nrm)
% Static scene features are repeated along time, so one sequence input suffices.
M.kind = 'gru'; M.K = cfg.K; [Q,Z] = gruInputs(M,W,cfg);
m = size(Q,1); t = size(Q,2);
X = cat(3,Q,repmat(permute(Z,[1 3 2]),[1 t 1]));          % windows x time x channel
Y = [W.Y-predictCV(W,cfg) W.X];
if isempty(nrm)
    F = reshape(X,m*t,[]); nrm.m = mean(F,1); nrm.s = std(F,0,1); nrm.s(nrm.s<1e-6) = 1;
    nrm.ym = mean(Y,1); nrm.ys = std(Y,0,1);
end
X = (X-reshape(nrm.m,1,1,[]))./reshape(nrm.s,1,1,[]);
X = single(permute(X,[2 3 1]));                           % time x channel x batch
T = single((Y-nrm.ym)./nrm.ys);
end
