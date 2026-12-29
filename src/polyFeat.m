function F = polyFeat(gxy,geom)
%POLYFEAT  Bivariate monomials up to total degree GEOM.deg.
q = bsxfun(@minus,gxy,geom.mean)/geom.scale;
F = [];
for i = 0:geom.deg
    for j = 0:geom.deg-i
        F(:,end+1) = q(:,1).^i .* q(:,2).^j; %#ok<AGROW>
    end
end
end
