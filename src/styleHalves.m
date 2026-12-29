function H = styleHalves(S,E,L,cfg,lim)
%STYLEHALVES  Style descriptors of every vehicle, separately for the first and the
%   second half of its passage (3 s are discarded between the halves).
%   Columns of H.F1/H.F2: log time gap, acceleration s.d., speed relative to the
%   neighbouring lanes, lateral wander, leader-speed coupling.
%   Columns of H.T1/H.T2: traffic seen in that half: mean speed, leader
%   acceleration s.d., leader speed s.d., leader's own time gap, lane.
ok = S.t>=lim(1) & S.t<=lim(2) & E.age>40 & S.lane<=cfg.nThrough & S.cls==2;
ld = L.lead; g = ld>0; gap = nan(size(E.y)); gap(g) = E.y(ld(g))-S.len(ld(g))-E.y(g);
gap(gap>80 | gap<0.5) = nan; tg = log(gap./max(E.v,2));
la = nan(size(gap)); la(g) = E.a(ld(g)); lv = la; lv(g) = E.v(ld(g));
ltg = nan(size(gap)); ltg(g) = tg(ld(g));
nb = nanmeanRows([L.vL L.vR]); rs = E.v-nb;
seg = S.seg; first = find([true; diff(seg)~=0]); last = [first(2:end)-1; numel(seg)];
n = numel(first); H.F1 = nan(n,5); H.F2 = H.F1; H.T1 = H.F1; H.T2 = H.F1; H.veh = S.veh(first);
for i = 1:n
    r = (first(i):last(i))'; r = r(ok(r));
    if numel(r)<330 || numel(unique(S.lane(r)))>1, continue, end   % >=33 s, one lane
    h = floor(numel(r)/2); A = r(1:h-15); B = r(h+16:end);
    [H.F1(i,:),H.T1(i,:)] = desc(A); [H.F2(i,:),H.T2(i,:)] = desc(B);
end
k = all(isfinite([H.F1 H.F2 H.T1 H.T2]),2);
f = fieldnames(H); for j = 1:numel(f), H.(f{j}) = H.(f{j})(k,:); end

    function [f,t] = desc(q)
        o = isfinite(tg(q)); 
        if mean(o)<0.8, f = nan(1,5); t = f; return, end
        p = q(o); x = E.x(p); x = x-conv(x,ones(41,1)/41,'same')./conv(ones(numel(p),1),ones(41,1)/41,'same');
        c = [ones(numel(p),1) lv(p)-E.v(p)]\E.a(p);            % response to relative speed
        nbk = rs(p); nbk = nbk(isfinite(nbk)); if isempty(nbk), nbk = 0; end
        f = [median(tg(p)) log(std(E.a(p))) mean(nbk) log(std(x)+0.01) c(2)];
        lt = ltg(p); lt = lt(isfinite(lt)); if isempty(lt), lt = NaN; end
        t = [mean(E.v(p)) log(std(la(p))) log(std(lv(p))+0.05) median(lt) mean(S.lane(p))];
    end
end

function m = nanmeanRows(X)
b = isfinite(X); X(~b) = 0; m = sum(X,2)./sum(b,2);
end
