function sc = injectEvent(sc,kind,level,tb,Ts)
%INJECTEVENT  Put an invented event into a recorded scenario (stress tests only).
%   KIND 'brake'  : at TB seconds the followed car brakes with LEVEL m/s^2 to a stop.
%   KIND 'cutin'  : at TB seconds a car of LEVEL metres length appears 2 m behind the
%                   followed car and copies its motion; the others move up one place.
%   The noise-free recorded measurement error of the followed car is kept.
k = round(tb/Ts)+1; n = sc.n; assert(n>k+1,'track too short'); j = (k:n)'; e = sc.raw(:,1)-sc.truth;
if strcmp(kind,'brake')
    v = (sc.truth(k)-sc.truth(k-5))/(5*Ts); t = min((j-k)*Ts,max(v,0)/level);
    sc.truth(j) = sc.truth(k)+max(v,0)*t-0.5*level*t.^2; sc.raw(:,1) = sc.truth+e;
else
    back = sc.len(k,1)+2; sc.raw(j,2:5) = sc.raw(j,1:4); sc.rawId(j,2:5) = sc.rawId(j,1:4); sc.len(j,2:5) = sc.len(j,1:4);
    sc.truth(j) = sc.truth(j)-back; sc.raw(j,1) = sc.raw(j,1)-back; sc.rawId(j,1) = 60000; sc.len(j,1) = level;
end
m = sc.raw+sc.noise; i = sc.rawId.*sc.mask; d = sc.delay;
sc.meas = [zeros(d,6); m(1:n-d,:)]; sc.id = [zeros(d,5); i(1:n-d,:)];
end
