function u = hfControl(gap,vT,vE,aPrev,p,half,trust,mode,par,T,aT)
%HFCONTROL  HHSTEPCONTROLLER for many situations at once (one row each), forecast available.
%   Same formulas, only written for vectors, because a warning needs 50 future steps from
%   every sample. tests/hf_tests.m compares it with the frozen function on random inputs.
s0 = par(1); Tg = par(2); g = gap; w = vT; j = round(par(11)/0.2); N = numel(gap);
if mode>0 && j>=1
    h = 0.2*j;
    if mode==1, g = gap+(vT-vE)*h;
    else, a = max(j-1,1); g = gap+p(:,j)-vE*h; w = max((p(:,j+1)-p(:,a))/(0.2*(j+1-a)),0); end
end
aNom = min(max(par(3)*(g-s0-Tg*vE)+par(4)*(w-vE),par(6)),par(5));
if mode==3 && par(16)>-90
    aReq = -max(vE-vT,0).^2./(2*max(gap-s0,0.3)); i = aT<par(17);
    aReq(i) = min(aReq(i),-vE(i).^2./(2*max(gap(i)-s0-max(vT(i),0).^2./(2*aT(i)),0.3)));
    i = aReq<par(16); q = min(par(16)-aReq(i),1); aNom(i) = max(min(aNom(i),(1-q)*par(5)+q.*aReq(i)),par(6));
end
aPred = par(5)*ones(N,1);
if mode==3
    for i = 1:25
        h = 0.2*i; if h>par(10), break, end
        f = p(:,i); k = trust>0.5; f(k) = max(p(k,i)-half(k,i),0);
        aPred = min(aPred,(gap+f-vE*h-s0-par(7)*vE)/(0.5*h^2+par(7)*h));
    end
    k = trust<0.5; aPred(k) = min(aPred(k),aNom(k)-0.5); aPred = max(aPred,par(6));
end
a = min(aNom,aPred); dv = vE-vT; jm = par(9)*ones(N,1);
need = -dv.^2./(2*max(gap-0.5*s0,0.3)); i = dv>0.5 & need<par(6); a(i) = max(need(i),par(8)); jm(i) = 4*par(9);
u = aPrev+min(max(a-aPrev,-jm*T),jm*T);
end
