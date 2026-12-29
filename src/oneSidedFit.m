function [y,v,a] = oneSidedFit(z,seg,win,T,E)
%ONESIDEDFIT  Position, speed, acceleration from a parabola through the last WIN
%   samples, evaluated at the newest one. Causal counterpart of SGSMOOTH.
%   Rows with too little history keep the Kalman estimate in E.
k = (-(win-1):0)'*T; H = [ones(win,1) k k.^2/2]; w = (H'*H)\H';    % 3 x win, oldest first
f = @(j) filter(fliplr(w(j,:)),1,z);
y = f(1); v = f(2); a = f(3);
n = numel(z); first = find([true; diff(seg)~=0]); pos = (1:n)'-first(seg-seg(1)+1);
b = pos<win-1; y(b) = E.y(b); v(b) = E.v(b); a(b) = E.a(b);
end
