function j = hf2Wave(T)
%HF2WAVE  Jerk of T seconds with peak 1 (10 Hz): second derivative of a speed bump, as in HFTWINS.
%   No change of speed and of acceleration remains.
n = round(10*T); t = (0:n+1)'/(n+1); v = sin(pi*t).^4; j = diff(v,2); j = j-mean(j); j = j/max(abs(j));
end
