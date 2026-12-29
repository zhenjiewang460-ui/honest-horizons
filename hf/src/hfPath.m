function V = hfPath(p,v,n)
%HFPATH  Smooth speed profile of the followed car for a displacement forecast.
%   P 1..25 columns at 0.2 ... 5 s, V present speed. P is approximated by
%   v*h + c2*h^2 + c3*h^3 + c4*h^4 (least squares), because a forecast at 25 separate horizons
%   has small steps that would look like jerk. Returns speeds at 0, 0.1, ... (n+1 columns);
%   after 5 s the speed is held.
h = (1:25)*0.2; B = [h.^2; h.^3; h.^4]; c = (p-v*h)*(B'/(B*B')); t = min((0:n)*0.1,5);
V = max(bsxfun(@plus,v,c*[2*t; 3*t.^2; 4*t.^3]),0);
end
