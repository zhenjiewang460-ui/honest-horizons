function [Q,Z] = gruInputs(M,W,cfg)
%GRUINPUTS  Sequence and static inputs of the recurrent models.
%   M.K may be a scalar or one value per window. With K = 0 every channel that refers to a leader is blanked.
Q = featSeq(W); Z = featStatic(W,cfg,M.K);
Q = blankLeader(Q,M.K,cfg);
if strcmp(M.kind,'hybrid')           % physics forecasts as additional inputs
    C = predictCV(W,cfg);
    for k = 1:numel(M.p)
        P = predictWave(W,cfg,M.p{k})-C;  Z = [Z P(:,5:5:end)]; %#ok<AGROW>
    end
end
end
