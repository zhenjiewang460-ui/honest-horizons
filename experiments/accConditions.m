function [C,names] = accConditions()
%ACCCONDITIONS  Closed-loop conditions, rows [mode Tg preview k2 k1 s0].
%   Chosen on development block B with the rule in docs/PROTOCOL.md, then frozen.
%   Condition 1 is a textbook setting. Condition 2 is the best of about 180 reactive
%   settings (TUNEREACTIVE). The preview controllers got only a handful of trials.
C = [0 1.5 0   0.60 0.12 2.0
     0 1.6 0   0.15 0.55 2.5
     1 1.7 1.0 0.40 0.12 2.0
     2 1.6 1.0 0.40 0.12 2.0
     3 1.5 1.0 0.40 0.12 2.0];
names = {'reactive ACC, default','reactive ACC, tuned','preview, constant speed','preview, GRU','preview, GRU + 90 % bound'};
end
