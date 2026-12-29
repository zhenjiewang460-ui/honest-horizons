function ci = clusterBoot(E2,id,nB,E2ref)
%CLUSTERBOOT  95 % interval of an RMSE (or of an RMSE difference) by resampling
%   whole vehicles, because windows of one vehicle are not independent.
%   E2: squared errors, windows x columns. With E2REF the paired difference
%   RMSE(E2)-RMSE(E2REF) is resampled on the same vehicles.
[~,~,g] = unique(id); G = max(g); c = size(E2,2);
s = zeros(G,c); r = s; n = accumarray(g,1);
for j = 1:c
    s(:,j) = accumarray(g,double(E2(:,j)));
    if nargin>3, r(:,j) = accumarray(g,double(E2ref(:,j))); end
end
T = zeros(nB,c);
for b = 1:nB
    i = randi(G,G,1); N = sum(n(i));
    T(b,:) = sqrt(sum(s(i,:),1)/N);
    if nargin>3, T(b,:) = T(b,:)-sqrt(sum(r(i,:),1)/N); end
end
T  = sort(T,1);
ci = [T(max(1,round(0.025*nB)),:); T(round(0.975*nB),:)];
end
