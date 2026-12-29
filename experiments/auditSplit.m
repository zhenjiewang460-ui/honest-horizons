function [tr,te] = auditSplit(B,cfg)
%AUDITSPLIT  Fixed test windows and equally sized training pools on block B.
%   30 % of the vehicles are test vehicles; one fifth of their windows is the
%   test set. The 'window' pool contains the other four fifths, as it would
%   after a random split of windows, and is filled up with other vehicles.
hhSeed(cfg.seed);
v = unique(B.veh); v = v(randperm(numel(v)));
isT = ismember(B.veh,v(1:round(0.3*numel(v))));
c = find(isT); c = c(randperm(numel(c))); nTe = round(numel(c)/5);
te = sort(c(1:nTe)); rest = c(nTe+1:end);
o = find(~isT); o = o(randperm(numel(o)));
N = numel(o);
tr.vehicle = sort(o);
tr.window  = sort([rest; o(1:N-numel(rest))]);
end
