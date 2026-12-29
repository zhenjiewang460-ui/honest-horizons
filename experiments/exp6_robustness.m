function T = exp6_robustness(P,name,cfg,tag)
%EXP6_ROBUSTNESS  Error and coverage under degraded sensing.
%   Leaders visible (0..4), extra position noise, uncompensated latency. For noise
%   the online conformal tracker is scored as well (T.oN).
%   Latency: the last column refers to the forecast end point (5 s after measuring).
W = loadWindows(name,cfg); i = 1:3:numel(W.veh); V = subWindows(W,i); T.K = 0:4; j = [5 15 25];
for k = 0:4, [T.rK(k+1,:),T.cK(k+1,:)] = sc(V,k); end
T.sig = [0 0.1 0.3 0.6 1.0];
for q = 1:5
    if T.sig(q)==0, U = V; else, U = matchWindows(noisyWindows(name,T.sig(q),cfg),V); end
    [T.rN(q,:),T.cN(q,:)] = sc(U,4);
    [E3,Z3,g3] = pipelineErrors(P,U,cfg); s3 = scalePredict(P.U,Z3,g3);
    hf = onlineConformal(s3,abs(E3)./s3,U.t0,P.q,cfg.alpha,cfg.aciGamma,cfg); T.oN(q,:) = mean(abs(E3(:,j))<=hf(:,j),1);
end
T.lat = 0:0.2:0.6; [E,Z,g,F] = pipelineErrors(P,V,cfg); s = bsxfun(@times,scalePredict(P.U,Z,g),P.q);
for q = 0:3                                  % forecast is q*0.2 s old when used
    e = F(:,1:25-q)-V.Y(:,1+q:25);
    e2 = F(:,1+q:25)-V.Y(:,1+q:25); jj = min(j,25-q);
    T.rL(q+1,:) = sqrt(mean(e(:,jj).^2,1)); T.cL(q+1,:) = mean(abs(e(:,jj))<=s(:,jj),1);
    T.rLc(q+1,:) = sqrt(mean(e2(:,jj).^2,1));  % compensated: read the forecast q steps later
end
fprintf('--- %s\n',tag);
for k = 1:5, fprintf('leaders %d: rmse %s cover %s | noise %.1f m: rmse %s cover %s online %s\n',k-1,sprintf('%.2f ',T.rK(k,:)),sprintf('%.2f ',T.cK(k,:)),T.sig(k),sprintf('%.2f ',T.rN(k,:)),sprintf('%.2f ',T.cN(k,:)),sprintf('%.2f ',T.oN(k,:))); end
for q = 1:4, fprintf('latency %.1f s: rmse %s cover %s | compensated %s\n',T.lat(q),sprintf('%.2f ',T.rL(q,:)),sprintf('%.2f ',T.cL(q,:)),sprintf('%.2f ',T.rLc(q,:))); end
    function [r,c] = sc(U,k)
        [E1,Z1,g1] = pipelineErrors(P,U,cfg,k); h1 = bsxfun(@times,scalePredict(P.U,Z1,g1),P.q);
        r = sqrt(mean(E1(:,j).^2,1)); c = mean(abs(E1(:,j))<=h1(:,j),1);
    end
end
