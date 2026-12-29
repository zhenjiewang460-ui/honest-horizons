function U = scaleFit(Z,E,g)
%SCALEFIT  How large is the error likely to be in this situation?
%   Ridge regression of log(|error|+0.05 m) on the scene features and regime
%   indicators, one output per horizon. Positive by construction.
U.R = ridgeFit([Z regimeDummies(g)],log(abs(E)+0.05),1e-3);
end
