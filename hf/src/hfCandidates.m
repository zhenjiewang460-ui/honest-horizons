function c = hfCandidates()
%HFCANDIDATES  All parameters of the add-on. Candidates, not limits known from people.
%   Main values and the reason for them: docs/PROTOCOL_HF.md.
c.Ts = 0.1; c.warm = 41;                      % s, first sample of every evaluation (4 s)
c.jS = 0.3; c.jSgrid = [0.15 0.3 0.5 0.9];    % m/s^3, slight but lasting jerk
c.bridge = 1; c.bridgeGrid = [0.5 1 2];       % s, pause that does not end an episode
c.minLen = 5; c.minGrid = [3 5 10];           % s, shortest long episode
c.jJ = 2; c.jJgrid = [1 1.5 2 3];             % m/s^3, jolt
c.sep = 1;                                    % s, pause between two jolts
c.Lmin = 1; c.LminGrid = [0.5 1 2];           % s, shortest useful warning time
c.H = 4; c.Hgrid = [2 3 4 5];                 % s, look ahead
c.tol = 1;                                    % s, a warning stays valid this much longer than H (amendment 1, 0 = protocol)
c.burden = 1;                                 % warnings per minute allowed on block B
end
