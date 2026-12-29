function g = guardLevel()
%GUARDLEVEL  [aOn aB] of the braking guard in HHSTEPCONTROLLER [m/s^2].
%   Best compromise on block B. It reduces contacts with a hard braking leader, it does not
%   exclude them, see docs/PROTOCOL_V2.md and docs/REPORT_V2.md.
g = [-1.5 -1];
end
