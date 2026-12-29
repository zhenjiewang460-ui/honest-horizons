function s = scalePredict(U,Z,g)
%SCALEPREDICT  Expected error scale [m], windows x horizons.
s = exp(ridgePredict(U.R,[Z regimeDummies(g)]));
end
