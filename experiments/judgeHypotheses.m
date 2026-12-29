function F = judgeHypotheses(F)
%JUDGEHYPOTHESES  Apply the decision rules of docs/PROTOCOL.md mechanically.
%   Written before the test block was scored, so that the wording of the rules
%   cannot be adapted to the outcome.
row = @(s) F.pairs(strcmp(F.pairs(:,1),s),:); V = cell(0,3); ext = F.name(1)=='I';
w = {'refuted','supported'};
a = row('GRU K4 vs ridge K4'); b = row('GRU K4 vs IDM');
V(end+1,:) = {'H1',w{1+(a{4}<0 && b{4}<0)},sprintf('RMSE at 5 s vs ridge %+.2f m [%+.2f %+.2f]; vs IDM %+.2f m [%+.2f %+.2f]',a{2:4},b{2:4})};
a = row('GRU K4 vs GRU K1');
V(end+1,:) = {'H2',w{1+(a{5}<=-10)},sprintf('four leaders vs one: %+.1f %%',a{5})};
a = row('zero-phase inputs vs causal (GRU)');
V(end+1,:) = {'H3',w{1+(a{5}<=-10 && F.leak1s<=-50)},sprintf('zero-phase inputs: %+.1f %% at 5 s; %+.0f %% at 1 s',a{5},F.leak1s)};
c = F.unc.cov(4,[5 15 25]); s = F.unc.cov(2,[5 15 25]);
V(end+1,:) = {'H4',w{1+all(c>=0.88 & c<=0.92)},sprintf('online coverage at 1/3/5 s: %.3f %.3f %.3f',c)};
M = squeeze(mean(F.loop{1}.M,1)); d = M(:,5)-M(:,2); r = M(3,5)/M(3,2)-1; md = squeeze(min(F.loop{1}.M(:,7,:),[],1));
V(end+1,:) = {'H5',w{1+(r<=-0.20 && d(5)<=0.1 && d(2)<=0 && md(5)>=md(2))},sprintf('rms jerk %+.0f %%; mean time gap %+.2f s; time below 0.9 s %+.2f points; smallest distance %.1f m vs %.1f m',100*r,d(5),100*d(2),md(5),md(2))};
if isfield(F,'style')
    S = F.style; o = S.adj(2:5);
    V(end+1,:) = {'H6',w{1+(S.adj(1)>=0.5 && all(o<0.5) && max(S.ari(:))<0.3)},sprintf('time gap r = %.2f; largest other r = %.2f; largest ARI = %.2f',S.adj(1),max(o),max(S.ari(:)))};
end
if ext
    V(end+1,:) = {'H7',w{1+(max(abs(s-0.9))>0.03 && max(abs(c-0.9))<=0.03)},sprintf('static coverage %.3f %.3f %.3f; online %.3f %.3f %.3f',s,c)};
end
F.verdict = V;
end
