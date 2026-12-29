function J = hfRollout(s,v,a,u,y,len,V,half,trust,mode,par,Ts,tau,n)
%HFROLLOUT  Jerk that the ego car will produce if the followed car moves as in V.
%   One row per present time t0. Everything passed in is known at t0:
%   S,V0,A,U  own position, speed, acceleration and the command just issued
%   Y,LEN     estimated position of the followed car and its length
%   V         assumed speed of the followed car at t0, t0+0.1, ... (columns)
%   HALF,TRUST  interval of the controller at t0, kept for the whole look ahead
%   Assumptions: the car knows its own controller, its actuator lag and its present state;
%   the followed car keeps to V; later measurements bring no news. Column i of J is the jerk
%   at t0+i*Ts.
N = numel(s); J = zeros(N,n); P = [zeros(N,1) cumsum((V(:,1:end-1)+V(:,2:end))/2*Ts,2)]; A = [diff(V,1,2)/Ts zeros(N,1)];
q = (1:25)*2;                                                    % 0.2 ... 5 s in samples
for i = 1:n
    s = s+Ts*v; v0 = v; v = max(v0+Ts*a,0); a = a+Ts/tau*(u-a);   % same plant as SIMULATEREFERENCE
    k = min(i+1+q,size(P,2)); p = bsxfun(@minus,P(:,k),P(:,i+1));
    u = hfControl(y+P(:,i+1)-len-s,V(:,i+1),v,u,p,half,trust,mode,par,Ts,A(:,i+1));
    J(:,i) = (u-a)/tau;
end
end
