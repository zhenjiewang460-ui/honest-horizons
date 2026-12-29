function q = hfLookAhead(R,sc,mode,par,P,Ts,m)
%HFLOOKAHEAD  Largest |jerk| of the ego car expected in ten half-second bins after every sample.
%   Q is sample x bin x assumption about the followed car: 1 constant speed, 2 constant
%   acceleration, 3 GRU forecast, 4 lower and 5 upper 90 % bound, 6 its true future. Number 6 is a
%   yardstick and must never be used for a warning. Steps of 0.05 m/s^3 (uint8).
k = (41:sc.n)'; N = numel(k); w = m+45; vT = R.vT(k); aT = R.X(k,3); q = zeros(sc.n,10,6,'uint8'); t = (0:w)*Ts;
V{1} = repmat(vT,1,w+1); V{2} = max(bsxfun(@plus,vT,aT*min(t,5)),0);
V{3} = hfPath(R.p(k,:),vT,w); V{4} = hfPath(max(R.p(k,:)-R.half(k,:),0),vT,w); V{5} = hfPath(R.p(k,:)+R.half(k,:),vT,w);
d = [diff(sc.truth)/Ts; 0]; d(end) = d(end-1); V{6} = reshape(d(min(bsxfun(@plus,k,0:w),sc.n)),N,[]); V{6}(:,1) = vT;
for f = 1:6
    J = abs(hfRollout(R.s(k),R.v(k),R.a(k),R.cmd(k),R.y(k),sc.len(k,1),V{f},R.half(k,:),R.trust(k),mode,par,Ts,P.tauAct,m));
    for b = 1:10, q(k,b,f) = uint8(round(20*max(J(:,(b-1)*5+(1:5)),[],2))); end
end
end
