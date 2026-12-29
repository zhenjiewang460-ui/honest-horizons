function p = fitWave(W,cfg,K)
%FITWAVE  Fit the wave model: one delay tau (grid) and one blending weight per
%   horizon (closed form). 26 numbers in total, all from training windows.
best = inf; C = predictCV(W,cfg); D = W.Y-C;
for tau = 0.8:0.2:2.2
    q.tau = tau; q.K = K; q.w = 1;
    V = predictWave(W,cfg,q)-C;
    w = min(max(sum(V.*D,1)./max(sum(V.^2,1),1e-9),0),1);
    e = mean(mean((bsxfun(@times,V,w)-D).^2));
    if e<best, best = e; p = q; p.w = w; end
end
end
