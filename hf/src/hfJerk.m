function j = hfJerk(a,Ts)
%HFJERK  Jerk of a sampled acceleration, same definition as in LOOPMETRICS.
%   j(k) acts between sample k and k+1. The last value is repeated to keep the length.
j = diff(a(:))/Ts; j = [j; j(end)];
end
