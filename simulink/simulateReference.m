function R = simulateReference(sc,P,mode,par)
%SIMULATEREFERENCE  Reference implementation of the closed loop in plain MATLAB.
%   Executes the same step functions in the same order as the Simulink model
%   built by BUILD_HH_MODEL. run_simulink.m compares both sample by sample.
T = P.T; n = sc.n;
X = zeros(4,6); c = zeros(1,5); id = zeros(1,5); H = zeros(8,31);
lq = P.lq0; B = zeros(50,11); m = P.alpha; aPrev = 0;
s = sc.s0; v = sc.v0; a = 0;
R.gap = zeros(n,1); R.v = R.gap; R.a = R.gap; R.cmd = R.gap; R.vT = R.gap; R.trust = R.gap;
R.p = zeros(n,25); R.half = R.p; R.y = R.gap; R.s = R.gap; R.X = zeros(n,24);
for k = 1:n
    [X,c,id] = hhStepEstimator(X,c,id,sc.meas(k,:),sc.id(k,:),sc.v0,P.Gy,P.Gx,T);
    gap = X(1,1)-sc.len(k,1)-s;
    ctx = [gap v-X(2,1) 1 sc.adj(k,:)];
    [H,z] = hhStepFeatures(H,X,id,sc.len(k,:),ctx,P.Kvis,P.maxGap);
    [p,sg] = hhStepPredictor(H,z,k,P.W,P.R,P.b,P.D,P.d,P.O,P.o,P.nq,P.nz,P.ny,P.Us,P.Ub);
    [half,lq,B,tr,m] = hhStepConformal(p,sg,X(1,1),k,lq,B,m,P.alpha,P.gam);
    aCmd = hhStepController(gap,X(2,1),v,aPrev,p,half,k,tr,mode,par,T,X(3,1));
    R.gap(k)=sc.truth(k)-sc.len(k,1)-s; R.v(k)=v; R.a(k)=a; R.cmd(k)=aCmd; R.vT(k)=X(2,1);
    R.trust(k)=tr; R.p(k,:)=p; R.half(k,:)=half; R.y(k)=X(1,1); R.s(k)=s; R.X(k,:)=X(:)';
    aPrev = aCmd;
    s = s+T*v; v0 = v; v = max(v0+T*a,0); a = a+T/P.tauAct*(aCmd-a);   % forward Euler plant
end
end
