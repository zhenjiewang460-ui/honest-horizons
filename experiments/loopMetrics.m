function m = loopMetrics(R,Ts)
%LOOPMETRICS  Comfort and distance metrics of one closed-loop run (from t = 4 s).
%   [min time gap, share of time below 0.9 s, rms jerk, strongest braking,
%    mean time gap, rms acceleration, smallest distance in metres]
%   The time gap uses max(v,1 m/s) and is therefore blind to a car that stops
%   almost touching its leader; the smallest distance covers that case.
k = 41:numel(R.v); tg = R.gap(k)./max(R.v(k),1);
m = [min(tg) mean(tg<0.9) sqrt(mean((diff(R.a(k))/Ts).^2)) min(R.a(k)) mean(tg) sqrt(mean(R.a(k).^2)) min(R.gap(k))];
end
