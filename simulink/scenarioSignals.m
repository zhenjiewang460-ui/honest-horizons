function [scn,acc] = scenarioSignals(sc,mode,par,T)
%SCENARIOSIGNALS  Scenario struct -> [time data] matrices for From Workspace.
%   Time stamps are advanced by 1 us so that rounding of k*T can never select the
%   previous sample.
t = (0:sc.n-1)'*T-1e-6; t(1) = 0;
scn.meas = [t sc.raw]; scn.id = [t sc.rawId]; scn.len = [t sc.len]; scn.adj = [t sc.adj];
scn.truth = [t sc.truth]; scn.noise = [t sc.noise]; scn.mask = [t sc.mask];
acc.tStop = (sc.n-1)*T; acc.delay = sc.delay; acc.mode = mode; acc.par = par; acc.v0 = sc.v0; acc.s0 = sc.s0;
end
