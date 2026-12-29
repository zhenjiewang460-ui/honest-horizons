function r = hf2Warn(X,g,ctrl,score,L,H,tol,c,th)
%HF2WARN  Warnings of one controller with one score for the window L to H seconds ahead.
%   SCORE  1 to 7 as in HFSCORE, or a cell with one score vector per run (HF2_NEED).
%   TH     threshold; empty: the lowest with at most c.burden warnings per minute on block B.
%   Issue and judgement are the accepted functions HFISSUE and HFJUDGE of V2.4-HF.
%   R: th, n = [jolts warned warnings right late minutes] summed over the test blocks, N per run,
%   lead times, chance = recall of the same number of warnings at shifted times (mean of 200).
c.tol = tol; i = find(g(:,2)==ctrl); n = numel(i); J = cell(n,1); s = J; e = J; last = zeros(n,1);
for k = 1:n
    x = X{i(k)}; J{k} = hfJerk(double(x.a),c.Ts); last(k) = x.n-round(max(5,H+tol)/c.Ts);
    if iscell(score), s{k} = score{i(k)}; else, s{k} = hfScore(x,J{k},score,L,H); end
    q = abs(J{k}); q(1:c.warm-1) = 0; q = hfEpisodes(q>c.jJ,c.Ts,c.sep,0); e{k} = q(:,1);
end
if isempty(th), dev = find(g(i,1)==1); grid = [0.1:0.1:3 3.25:0.25:8]; th = grid(end);
    for y = grid, v = sum(count(dev,y),1); if v(3)/v(6)<=c.burden, th = y; break, end, end
end
t = find(g(i,1)>1); if isempty(t), t = (1:n)'; end, [r.N,r.lead,w] = count(t,th); r.th = th; r.n = sum(r.N,1); r.car = g(i(t),[1 3]);
r.recall = r.n(2)/max(r.n(1),1); r.precision = r.n(4)/max(r.n(3),1); r.falsePerMin = (r.n(3)-r.n(4))/r.n(6); r.jolts = r.n(1)/r.n(6);
a = round(L/c.Ts); b = round((H+tol)/c.Ts); hit = zeros(200,1);
for k = 1:numel(t), l = last(t(k))-c.warm+1; o = e{t(k)}; o = o(o>=c.warm+b & o<=last(t(k))+a); if isempty(o) || isempty(w{k}), continue, end
    q = mod(bsxfun(@plus,w{k}(:)'-c.warm,randi(l,200,1)),l)+c.warm; for h = o(:)', hit = hit+any(q<h-a & q>=h-b,2); end, end
r.chance = mean(hit)/max(r.n(1),1); r.p = (1+sum(hit>=r.n(2)))/201;
    function [N,lead,w] = count(k,y)
        N = zeros(numel(k),6); lead = []; w = cell(numel(k),1);
        for u = 1:numel(k), z = k(u); w{u} = hfIssue(s{z},J{z},y,H,c,last(z)); [N(u,:),d] = hfJudge(w{u},e{z},L,H,c,last(z)); lead = [lead;d]; end %#ok<AGROW>
    end
end
