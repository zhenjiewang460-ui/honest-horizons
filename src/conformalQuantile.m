function q = conformalQuantile(R,alpha,id)
%CONFORMALQUANTILE  Split-conformal quantile of the scores R (windows x horizons).
%   Windows of one vehicle are dependent, so the finite-sample rank uses the
%   number of VEHICLES, not the number of windows, and every vehicle gets the
%   same total weight (Dunn, Wasserman & Ramdas, 2023, pooled variant).
[~,~,u] = unique(id); G = max(u); n = accumarray(u,1); w = 1./n(u);
p = min((1-alpha)*(1+1/G),1);
q = zeros(1,size(R,2));
for j = 1:size(R,2)
    [r,o] = sort(R(:,j)); c = cumsum(w(o))/G;
    k = find(c>=p-1e-12,1); if isempty(k), k = numel(r); end
    q(j) = r(k);
end
end
