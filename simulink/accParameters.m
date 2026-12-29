function par = accParameters(c)
%ACCPARAMETERS  Parameter vector of HHSTEPCONTROLLER.
%   [s0 Tg k1 k2 aMax aMin Tmin aHard jMax hMax hPrev s0F TgF k1F k2F aOn aB]
%   ACCPARAMETERS(C) applies one row of ACCCONDITIONS: [mode Tg hPrev k2 k1 s0]. A
%   seventh element switches the fallback gains on (1) or off (0, the frozen test).
%   Elements eight and nine set the guard of V2, aOn and aB [m/s^2]; without them it is off.
%   Without input: the preview controller with fallback gains and guard, used in Simulink.
par = [2.0 1.5 0.12 0.4 1.5 -3.5 0.9 -8 5 4 1.0 2.5 1.6 0.55 0.15 guardLevel()];
if nargin>0
    par([2 11 4 3 1]) = [c(2) max(c(3),0.2) c(4) c(5) c(6)];
    if numel(c)<7 || c(7)==0, par(12) = 0; end
    par(16) = -99; if numel(c)>8, par(16:17) = c(8:9); end
end
end
