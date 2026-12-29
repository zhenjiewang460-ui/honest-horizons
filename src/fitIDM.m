function p = fitIDM(W,cfg,nSub)
%FITIDM  Calibrate IDM on the forecast error itself (5 s platoon rollouts).
%   The free speed is fixed at 30 m/s because congested data do not identify it.
i = round(linspace(1,numel(W.veh),nSub)); V = subWindows(W,i);
f = @(q) mean(mean((predictIDM(V,cfg,full(q))-V.Y).^2));
full0 = [1.2 2.5 1.0 1.5];
g = @(q) f([30 abs(q)]);
q = fminsearch(g,full0,optimset('MaxFunEvals',250,'TolX',1e-2,'TolFun',1e-3,'Display','off'));
p = [30 abs(q)];
    function r = full(q), r = q; end
end
