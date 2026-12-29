function i = pickExample(W,E)
%PICKEXAMPLE  A typical, not a flattering example.
%   A window in which traffic changes speed clearly and whose error equals the
%   median error of all such windows.
e = sqrt(mean(E.^2,2)); d = abs(W.Y(:,25)-5*W.v0); k = find(d>15 & W.v0>5 & W.y0>150 & W.y0<350); m = median(e(k)); [~,q] = min(abs(e(k)-m)); i = k(q);
fprintf('example window %d: vehicle %d, rms error %.2f m (median of %d comparable windows %.2f m)\n',i,W.veh(i),e(i),numel(k),m);
end
