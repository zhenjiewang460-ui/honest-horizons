function lxy = roadCoords(gxy,geom)
%ROADCOORDS  Apply the map returned by FITROADGEOMETRY.
lxy = polyFeat(gxy,geom)*geom.C;
end
