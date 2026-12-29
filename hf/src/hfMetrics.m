function [m,names] = hfMetrics(j,Ts,c)
%HFMETRICS  Jerk descriptors of one run. No descriptor is a comfort score.
%   C holds candidate parameters, see HFCANDIDATES. Groups:
%   1 classic          rms
%   2-6 sustained      share of time above jS, longest episode, time in episodes of at least
%                      cS.minLen, integral of |j|, integral above jS (both per minute)
%   7-11 transient     p95, p99, peak, jolts per minute, crest factor (peak/rms)
%   12 fourth-power mean, the averaging used by the vibration dose value, here on jerk
j = abs(j(:)); n = numel(j); T = n*Ts; r = sqrt(mean(j.^2)); s = sort(j);
q = @(p) s(max(1,ceil(p*n)));                                   % order statistic, no interpolation
E = hfEpisodes(j>c.jS,Ts,c.bridge,0); L = (E(:,2)-E(:,1)+1)*Ts; if isempty(L), L = 0; end
K = hfEpisodes(j>c.jJ,Ts,c.sep,0);
m = [r mean(j>c.jS) max(L) sum(L(L>=c.minLen))/T sum(j)*Ts*60/T sum(max(j-c.jS,0))*Ts*60/T ...
     q(0.95) q(0.99) s(n) size(K,1)*60/T s(n)/max(r,eps) mean(j.^4)^0.25];
names = {'rms','share above jS','longest episode [s]','share in long episodes','integral per min','integral above jS per min', ...
     'p95','p99','peak','jolts per min','crest factor','fourth-power mean'};
end
