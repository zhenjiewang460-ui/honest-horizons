function [geom,resid] = fitRoadGeometry(gxy,lxy,deg)
%FITROADGEOMETRY  Polynomial map from Global_X/Y [ft] to Local_X/Y [ft].
%   Fitted once on the raw file of block A, where both coordinate systems are
%   available in unsmoothed form, then applied to the other files.
if nargin<3, deg = 5; end
geom.deg  = deg;
geom.mean = mean(gxy,1);
geom.scale= 500;
F         = polyFeat(gxy,geom);
geom.C    = F(1:7:end,:)\lxy(1:7:end,:);
resid     = lxy - F*geom.C;
end
