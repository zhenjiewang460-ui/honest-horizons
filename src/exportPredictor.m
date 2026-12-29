function Q = exportPredictor(P,cfg)
%EXPORTPREDICTOR  Flatten a trained pipeline into numeric arrays for Simulink.
G = P.M.G; N = G.N;
Q.T = cfg.Ts; Q.maxGap = cfg.maxGap; Q.Kvis = 4; Q.tauAct = 0.4;
f = {'W','R','b','D','d','O','o'}; for i = 1:numel(f), Q.(f{i}) = double(N.(f{i})); end
Q.nq = [G.qm;G.qs]; Q.nz = [G.zm;G.zs]; Q.ny = [G.ym;G.ys];
Q.Us = [P.U.R.mu;P.U.R.sd;P.U.R.B']; Q.Ub = P.U.R.b0;
Q.lq0 = log(P.q(5:5:25)); Q.alpha = cfg.alpha; Q.gam = 0.02;
Q.Gy = kfGains(cfg.Ts,cfg.kf.sigJerk,cfg.kf.sigPos,100,3);
Q.Gx = kfGains(cfg.Ts,cfg.kf.sigLatA,cfg.kf.sigLat,100,2);
end
