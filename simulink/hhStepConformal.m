function [half,lqn,Bn,trust,mn] = hhStepConformal(p,s,y,n,lq,B,m,alpha,gam) %#codegen
%HHSTEPCONFORMAL  Online conformal monitor with physically delayed feedback.
%   Tracks the interval multiplier at 1..5 s. A forecast issued h seconds ago is
%   scored only now, when its outcome has been observed.
%   lq 1x5 log multipliers; B 50x11 buffer of [y+p(1..5s), s(1..5s), valid];
%   m  running miss rate (time constant 5 s); trust = 0 if the rate exceeds 3*alpha.
lqn = lq; mn = m; miss = 0; cnt = 0;
for j = 1:5
    r = 50-10*j+1;                       % row written j seconds ago (oldest first)
    if B(r,11)>0
        e = double(abs(y-B(r,j))>B(r,5+j)*exp(lq(j)));
        lqn(j) = min(max(lq(j)+gam*(e-alpha),-2),3);
        miss = miss+e; cnt = cnt+1;
    end
end
if cnt>0, mn = m+0.02*(miss/cnt-m); end
trust = double(mn<3*alpha);
i5 = 5:5:25;
Bn = [B(2:50,:); [y+p(i5) s(i5) double(n>=41)]];
q = interp1([0 1 2 3 4 5],[lqn(1) lqn],(1:25)*0.2);
half = s.*exp(q);
end
