function [c,r] = hf2AuthorChoice(c)
%HF2AUTHORCHOICE  The author's own change to mechanism A or B.
%   STATUS: AUTHOR-SPECIFIED PARAMETER, APPLIED BY DOT (AI). The unchanged lines are AI candidates (Claude).
%   The concepts behind them are the author's (docs/AUTHOR_ANSWERS.md). This file is for the author:
%   the author specified the kind parameter in chat, and independently supplied the calculations; Dot applied it.

% ---- the change: a formula or a value ------------------------------------------------------------
c.curve = @(x) 1-20.^(-x);     % 1 how calm builds up, x = seconds since the last jolt / 10
c.beta  = 0.5;                 % 2 weight of the duration (the peak has weight 1)
c.tau   = 60;                  % 3 seconds after which an earlier jolt counts only 37 %
c.kind = 0;                    % AUTHOR: any recurrent jolt counts, irrespective of direction or peak similarity

% ---- the record: empty means "not done" ----------------------------------------------------------
r.what   = 'c.kind = 0 (previously 2); c.tau remains 60 s';                 % what I changed
r.why    = 'Frequent jolts can cause worry even if their direction and intensity differ; isolated concern largely fades after three minutes.';                 % why, from my own experience of riding
r.date   = '2026-12-29';
r.handAI = [2.372 0.621 0.571];      % [M S B] of the SECOND jolt of the exercise, candidate values
r.handMy = [2.372 0.621 0.714];      % [M S B] of the same jolt with my change
end
