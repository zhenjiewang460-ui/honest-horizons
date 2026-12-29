function q = authorJoltContrast(j,Ts,first)
%AUTHORJOLTCONTRAST  How abrupt is each jolt, given the ride just before it?
%   >>> THIS FILE IS THE AUTHOR'S OWN PART. It is empty on purpose. <<<
%
%   Input   j      jerk of one run [m/s^3], one value every Ts seconds, column
%           Ts     sample time [s], 0.1
%           first  sample at which each jolt begins (from hfEpisodes), column
%   Output  q      one number per jolt, same size as FIRST. Larger = more abrupt.
%
%   Decide yourself and write the reason next to each line:
%     1  How many seconds before the jolt count as "the ride just before"?
%     2  What describes that ride: rms, median, share of time above a limit, ...?
%     3  How is the size of the jolt measured: its first sample, its peak, ...?
%     4  Ratio, difference or something else? What happens after a perfectly calm phase,
%        where a ratio would divide by zero?
%     5  What is returned for a jolt so early in the run that there is hardly any "before"?
%   Tools you may use: hfEpisodes, or plain max, mean, sqrt. Keep it below 20 lines.
%   The idea (a jolt after calm feels stronger) is the author's. This header and the outline below were written with AI (Claude).

error('HF:authorOpen','authorJoltContrast is still empty. It is the author''s own part, see hf/author/练习说明.md');

% q = zeros(size(first));
% for i = 1:numel(first)
%     before = j( ... );      % your choice 1
%     calm   = ...;           % your choice 2
%     jolt   = ...;           % your choice 3
%     q(i)   = ...;           % your choices 4 and 5
% end
end
