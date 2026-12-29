function c = hf2Candidates()
%HF2CANDIDATES  All parameters of V2.5-HF2. Candidates, not constants of human perception.
%   Origin of each value: docs/PROTOCOL_HF2.md and docs/AUTHOR_ANSWERS.md. Written with AI (Claude).
c = hfCandidates();                             % sample time, jolt limit, warning rules of V2.4-HF
% A, startle against the background
c.T10 = 10;            c.T10grid = [5 7.5 10 15 20];    % s, calm has nearly settled (author's prior)
c.curve = @hf2Growth;  c.curves = {@hf2Growth,@(x) x./(x+1/19),@(x) min(x,1)}; c.curveNames = {'exponential','hyperbola','ramp'};
c.jc = 2;              c.jcGrid = [1 2 4];              % m/s^3, mean shaking that leaves no contrast
c.beta = 0.5;          c.betaGrid = [0 0.25 0.5 0.75];  % exponent of the duration, the peak has 1
c.calmStart = false;                                    % true: the ride before the first sample was calm
c.g = [0 0.5 1 2 5 Inf];                                % UNKNOWN factor of the context, never chosen
% B, recurrence
c.Tb = 10;             c.TbGrid = [0 3 10 20];          % s, pause that makes a new incident (0: any)
c.tau = 60;            c.tauGrid = [20 60 180 Inf];     % s, memory for earlier jolts
c.kind = 2;            c.kindNames = {'any','direction','direction and peak'};  % 0, 1, 2
c.minRuns = 20;                                         % runs with two jolts, below: not assessable
end
