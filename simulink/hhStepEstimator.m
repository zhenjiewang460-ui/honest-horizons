function [Xn,cn,idn] = hhStepEstimator(X,c,id,meas,idm,v0,Gy,Gx,T) %#codegen
%HHSTEPESTIMATOR  One 10 Hz step of the causal state estimator for 5 vehicles.
%   Column 1 is the predicted vehicle, columns 2..5 are its leaders 1..4.
%   X    4x5  [position; speed; acceleration; 0]; column 1 row 4 unused
%        plus lateral position and speed of vehicle 1 in X(:,6) = [x;u;0;0]
%   c    1x5  samples since (re)initialisation,  id 1x5 track identities
%   meas 1x6  positions y(1..5) and lateral position of vehicle 1
%   idm  1x5  measured track identity, 0 = not visible in this sample
%   A measurement that is not finite is treated like a drop-out. Otherwise a single NaN
%   from a sensor would stay in the state for the rest of the track.
%   v0        start speed for the very first sample
%   Gy   3xN, Gx 2xN  gain schedules from KFGAINS
Xn = X; cn = c; idn = id; N = size(Gy,2);
for k = 1:5
    bad = ~isfinite(meas(k)) || (k==1 && ~isfinite(meas(6)));
    if idm(k)==0 || bad
        if c(k)>0                       % drop-out: predict only, keep the track
            Xn(1,k) = X(1,k)+T*X(2,k)+T^2/2*X(3,k);
            Xn(2,k) = max(X(2,k)+T*X(3,k),0);
            Xn(3,k) = X(3,k)*0.95;      % fade the acceleration without data
        end
        idn(k) = 0;
    elseif c(k)==0 || (id(k)~=0 && id(k)~=idm(k)) || (id(k)==0 && abs(meas(k)-X(1,k))>8)
        cn(k) = 1; idn(k) = idm(k);     % new object: restart this filter
        vs = v0; if k>1 && c(1)>1, vs = X(2,1); end
        Xn(1,k) = meas(k); Xn(2,k) = vs; Xn(3,k) = 0;
        if k==1, Xn(1,6) = meas(6); Xn(2,6) = 0; end
    else
        cn(k) = c(k)+1; g = min(cn(k),N); idn(k) = idm(k);
        yp = X(1,k)+T*X(2,k)+T^2/2*X(3,k); vp = X(2,k)+T*X(3,k); ap = X(3,k);
        e  = meas(k)-yp;
        Xn(1,k) = yp+Gy(1,g)*e; Xn(2,k) = vp+Gy(2,g)*e; Xn(3,k) = ap+Gy(3,g)*e;
        if k==1
            xp = X(1,6)+T*X(2,6); ex = meas(6)-xp;
            Xn(1,6) = xp+Gx(1,g)*ex; Xn(2,6) = X(2,6)+Gx(2,g)*ex;
        end
    end
end
end
