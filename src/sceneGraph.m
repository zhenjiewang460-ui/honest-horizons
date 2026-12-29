function L = sceneGraph(S,E,cfg)
%SCENEGRAPH  For every vehicle-frame find who is around, at that same instant.
%   L.lead  row index of the next vehicle downstream in the same lane (0: none)
%   L.foll  row index of the next vehicle upstream  in the same lane (0: none)
%   L.vL, L.vR  mean speed of the nearest leader/follower in the left/right lane
%   Uses causally filtered positions only.
n    = numel(S.y);
key  = double(S.frame)*1e6 + S.lane*2e4*2 + min(max(E.y,0),1.5e4);
[ks,o] = sort(key);
fl   = S.frame(o); la = S.lane(o);
same = fl(1:end-1)==fl(2:end) & la(1:end-1)==la(2:end);
L.lead = zeros(n,1); L.foll = zeros(n,1);
i = find(same);
L.lead(o(i))   = o(i+1);
L.foll(o(i+1)) = o(i);
L.vL = neighbourSpeed(-1); L.vR = neighbourSpeed(+1);

    function v = neighbourSpeed(d)
        q  = key + d*4e4;                     % same y, neighbouring lane
        [~,oo] = sort([ks; q]);               % rank of q among the sorted keys
        c = cumsum(oo<=n); up = zeros(2*n,1); up(oo) = c;
        up = up(n+1:end);                     % last vehicle at or behind q
        v  = nan(n,1); c = zeros(n,1); s = zeros(n,1);
        for j = 0:1
            r  = up + j;
            ok = r>=1 & r<=n;
            ok(ok) = fl(r(ok))==S.frame(ok) & la(r(ok))==S.lane(ok)+d;
            ii = find(ok); rr = o(r(ii));
            near = abs(E.y(rr)-E.y(ii))<60;
            ii = ii(near); rr = rr(near);
            s(ii) = s(ii)+E.v(rr); c(ii) = c(ii)+1;
        end
        v(c>0) = s(c>0)./c(c>0);
    end
end
