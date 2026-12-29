function [aCmd,aNom,aPred] = hhStepController(gap,vT,vE,aPrev,p,half,n,trust,mode,par,T,aT) %#codegen
%HHSTEPCONTROLLER  Constant-time-gap ACC with optional forecast preview and bound.
%   mode 0: reactive ACC                  1: preview with constant-speed forecast
%        2: preview with GRU forecast      3: 2 + constraint on the lower conformal bound
%   par = [s0 Tg k1 k2 aMax aMin Tmin aHard jMax hMax hPrev s0F TgF k1F k2F aOn aB]
%   s0F..k2F are the gains used while no forecast is available (first 4 s of a track).
%   s0F = 0 keeps the preview gains, which is how the frozen test was run.
%   Guard (V2), independent of the forecast: aReq is the constant deceleration needed to
%   stay s0 behind a leader that keeps its speed or, if its measured acceleration aT is
%   below aB, behind one that keeps braking with -aT until it stops. Above aOn the guard is
%   inactive, below aOn-1 the command may not exceed aReq, linear in between. A forecast
%   can then not cancel necessary braking. aOn = -99 switches the guard off.
%   Preview: the ACC law is evaluated for the situation expected hPrev seconds
%   ahead (gap and leader speed forecast, own speed held).
%   Constraint for every horizon h, constant ego acceleration a:
%      gap + p(h) - margin(h) - (vE*h + a*h^2/2)  >=  s0 + Tmin*(vE + a*h)
%   which is linear in a and can be solved for the largest admissible value.
s0 = par(1); Tg = par(2); k1 = par(3); k2 = par(4);
if mode>0 && n<41 && par(12)>0, s0 = par(12); Tg = par(13); k1 = par(14); k2 = par(15); end
g = gap; w = vT; j = round(par(11)/0.2);
if mode>0 && n>=41 && j>=1
    h = 0.2*j;
    if mode==1
        g = gap+(vT-vE)*h;
    else
        g = gap+p(j)-vE*h;  w = max((p(j+1)-p(max(j-1,1)))/(0.2*(j+1-max(j-1,1))),0);
    end
end
aNom = min(max(k1*(g-s0-Tg*vE)+k2*(w-vE),par(6)),par(5));
if mode==3 && par(16)>-90
    aReq = -max(vE-vT,0)^2/(2*max(gap-s0,0.3));
    if aT<par(17), aReq = min(aReq,-vE^2/(2*max(gap-s0-max(vT,0)^2/(2*aT),0.3))); end
    if aReq<par(16)
        q = min(par(16)-aReq,1); aNom = max(min(aNom,(1-q)*par(5)+q*aReq),par(6));
    end
end
aPred = par(5);
if mode==3 && n>=41
    for i = 1:25
        h = 0.2*i; if h>par(10), break, end
        f = p(i); if trust>0.5, f = max(p(i)-half(i),0); end
        a = (gap+f-vE*h-s0-par(7)*vE)/(0.5*h^2+par(7)*h);
        aPred = min(aPred,a);
    end
    if trust<0.5, aPred = min(aPred,aNom-0.5); end      % degraded: open the gap
    aPred = max(aPred,par(6));
end
a = min(aNom,aPred);
dv = vE-vT; jm = par(9);
if dv>0.5                                 % kinematic last resort, same in all modes
    need = -dv^2/(2*max(gap-0.5*s0,0.3));
    if need<par(6), a = max(need,par(8)); jm = 4*par(9); end
end
aCmd = aPrev+min(max(a-aPrev,-jm*T),jm*T);
end
