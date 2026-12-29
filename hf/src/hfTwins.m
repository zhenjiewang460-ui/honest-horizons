function T = hfTwins()
%HFTWINS  Invented jerk signals of 60 s (10 Hz) in pairs that some descriptors cannot separate.
%   Every signal is a sequence of blocks that leave speed and acceleration unchanged, so the
%   car stays in traffic. Synthetic, no recorded data.
%   1a 1b  same rms: two jolts in a calm ride, or lasting slight jerk
%   2a 2b  same samples in another order: 15 separate waves with pauses, or one long phase
%   3a 3b  same samples: the jolt follows a rough phase at once, or comes after 13 s of calm
w = wave(3,1); j = wave(2,1); z = @(s) zeros(round(10*s),1); r = @(x) x*0.4/sqrt(mean(x.^2));
T(1).name = '1a two jolts'; T(1).j = r([z(18);j;z(20);j;z(18)]); T(2).name = '1b lasting'; T(2).j = r(repmat(w,20,1));
T(3).name = '2a with pauses'; T(3).j = 0.8*repmat([w;z(1.5)],13,1); T(3).j(end+(1:15)) = 0; T(4).name = '2b one phase'; T(4).j = 0.8*[repmat(w,13,1);z(21)];
k = 0.6*repmat(w,10,1); J = 3*j; T(5).name = '3a jolt in rough phase'; T(5).j = [k;J;z(28)]; T(6).name = '3b jolt after calm'; T(6).j = [k;z(13);J;z(15)];
end
function j = wave(T,A)
% Second derivative of a speed bump: no change of acceleration and of speed remains.
n = round(10*T); t = (0:n+1)'/(n+1); v = sin(pi*t).^4; j = diff(v,2); j = j-mean(j); j = A*j/max(abs(j));
end
