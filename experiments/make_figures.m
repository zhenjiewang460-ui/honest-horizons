function make_figures(name)
%MAKE_FIGURES  All figures from saved results; no number is typed in by hand.
%   MAKE_FIGURES('C') uses the locked test block (default). Figures 3 and 5 show
%   development block B, because the split audit needs the training block.
if nargin<1, name = 'C'; end
cfg = hhConfig(); root = projectRoot(); c = fullfile(root,'cache'); T = load(fullfile(c,['final_' name '.mat'])); F = T.F;
T = load(fullfile(c,'dev_summary.mat')); D = T.D; st = hhStyle(); id = @(m,k) find(strcmp(F.model,m) & F.K==k);
if exist('OCTAVE_VERSION','builtin'), try, graphics_toolkit('qt'); catch, end, end %#ok<NOCOM>
% 1 ---- one forecast in its traffic
S = loadBlock(siteOf(name,cfg)); W = loadWindows(name,cfg); P = load(fullfile(c,'final_s1.mat')); P = P.P;
[E,Z,g,Y] = pipelineErrors(P,W,cfg); H = bsxfun(@times,scalePredict(P.U,Z,g),P.q); i = pickExample(W,E);
figSpaceTime(S,W,Y,H,i,W.lane(i),W.t0(i)+[-12 14],'fig1_forecast_in_traffic');
% 2 ---- error against horizon
k = [id('cv',0) id('idm',4) id('ridge',4) id('gru',1) id('gru',4)];
figRmse(F.rmse(k,:),{'constant speed','IDM platoon','ridge, 4 leaders','GRU, 1 leader','GRU, 4 leaders'},'Locked test block C: error by forecast horizon','fig2_error_by_horizon');
% 3 ---- leakage audit (development block)
r = {'random windows','vehicles, same minutes','zero-phase filter 1.1 s','zero-phase filter 2.1 s','zero-phase filter 4.1 s'}; j = [1 2 4 5 6]; m = [3 2];
G.m = D.leak(j,m,1); G.lo = D.leak(j,m,2); G.hi = D.leak(j,m,3);
figDots(G,r,{'GRU','ridge'},'Change of the 5 s RMSE against the leak-free protocol [%]','What a leak seems to gain (block B)','fig3_leakage_audit','%+.1f');
% 4 ---- value of the leaders ahead
G = struct(); for q = 0:4, a = id('gru',q); b = id('ridge',q); G.m(q+1,:) = [F.rmse(a,25) F.rmse(b,25)]; G.lo(q+1,:) = [F.ci(a,1) F.ci(b,1)]; G.hi(q+1,:) = [F.ci(a,2) F.ci(b,2)]; end
figDots(G,{'no leader','1 leader','2 leaders','3 leaders','4 leaders'},{'GRU','ridge'},'RMSE at 5 s [m]','Value of each visible leader (block C)','fig4_leaders','%.2f');
% 5 ---- coverage minute by minute
f = figure('visible','off'); ax = axes('Parent',f,'Position',[0.10 0.16 0.68 0.73]); hold(ax,'on'); U = F.unc; mi = 0.5:size(U.covMin,2)-0.5; ok = U.covMin(2,:)>0; ok([1 end]) = false;
plot(ax,[0 numel(mi)],[90 90],'-','Color',st.ink2,'LineWidth',1); col = [st.gray;st.orange;st.blue]; q = [1 2 4]; nm = {'constant width','scaled, static','scaled, online'}; ye = zeros(1,3);
for s = 1:3, plot(ax,mi(ok),100*U.covMin(q(s),ok),'-','Color',col(s,:),'LineWidth',2); ye(s) = 100*U.covMin(q(s),find(ok,1,'last')); end
[~,o] = sort(ye); for s = 2:3, ye(o(s)) = max(ye(o(s)),ye(o(s-1))+1.6); end
for s = 1:3, xe = mi(find(ok,1,'last'))+0.25; plot(ax,xe,ye(s),'o','MarkerSize',6,'MarkerFaceColor',col(s,:),'MarkerEdgeColor',col(s,:),'Clipping','off'); text(xe+0.25,ye(s),nm{s},'Parent',ax,'Color',st.ink,'FontSize',10,'FontName','DejaVu Sans','Clipping','off'); end
xlim(ax,[0 mi(find(ok,1,'last'))+0.25]); ylim(ax,[min(80,floor(min(min(100*U.covMin(q,ok)))/5)*5) 100]); niceAxes(ax,'Minute of the recording','Coverage of the 5 s interval [%]','Locked test block C: do 90 % intervals keep their promise?'); saveFigure(f,'fig5_coverage_over_time',[18 9.5]);
% 6 ---- driving style
if isfield(F,'style')
    s = F.style; G = struct('m',[s.raw' s.adj'],'lo',[s.rawCI(:,1) s.adjCI(:,1)],'hi',[s.rawCI(:,2) s.adjCI(:,2)]);
    figDots(G,s.names,{'raw','adjusted for traffic'},'Split-half correlation of the same driver','Only the time gap is stable (block C)','fig6_style_reliability','%.2f');
end
% 7 ---- degraded sensing
f = figure('visible','off'); R = F.rob; tt = {'RMSE at 5 s [m]','Coverage at 5 s [%]'};
for q = 1:2
    ax = axes('Parent',f,'Position',[0.09+0.5*(q-1) 0.17 0.39 0.70]); hold(ax,'on');
    if q==1, plot(ax,R.sig,R.rN(:,3),'-o','Color',st.blue,'LineWidth',2,'MarkerSize',6,'MarkerFaceColor',st.blue); ylim(ax,[0 1.15*max(R.rN(:,3))]); for z = 1:5, text(R.sig(z),R.rN(z,3)+0.06*max(R.rN(:,3)),sprintf('%.1f',R.rN(z,3)),'Parent',ax,'HorizontalAlignment','center','Color',st.ink,'FontSize',10); end
    else
        plot(ax,[0 1],[90 90],'-','Color',st.ink2,'LineWidth',1); h1 = plot(ax,R.sig,100*R.cN(:,3),'-o','Color',st.orange,'LineWidth',2,'MarkerSize',6,'MarkerFaceColor',st.orange); h2 = plot(ax,R.sig,100*R.oN(:,3),'-o','Color',st.blue,'LineWidth',2,'MarkerSize',6,'MarkerFaceColor',st.blue);
        ylim(ax,[50 100]); legend(ax,[h1 h2],{'static','online'},'Location','southwest','FontSize',10,'Box','off');
    end
    xlim(ax,[-0.08 1.08]); niceAxes(ax,'Added position noise, s.d. [m]',tt{q},tt{q});
end
saveFigure(f,'fig7_sensor_noise',[18 9]);
% 8 ---- closed loop
[C,nm] = accConditions(); L = F.loop; f = figure('visible','off'); tt = {'Rms jerk [m/s^3]','Smallest distance [m], x = worst run'}; mm = [3 7]; n = size(C,1); hhSeed(3);
for q = 1:2
    ax = axes('Parent',f,'Position',[0.29+0.37*(q-1) 0.17 0.32 0.68]); hold(ax,'on'); 
    for i2 = 1:n, for s = 1:2
        x = L{s}.M(:,mm(q),i2); b = zeros(500,1); for z = 1:500, b(z) = mean(x(randi(numel(x),numel(x),1))); end, b = sort(b); cc = st.blue; if s==2, cc = st.orange; end
        y = n+1-i2+0.14*(3-2*s); plot(ax,b([13 488]),[y y],'-','Color',cc,'LineWidth',1.8); plot(ax,mean(x),y,'o','MarkerSize',7,'MarkerFaceColor',cc,'MarkerEdgeColor','w');
        if q==2, plot(ax,min(x),y,'x','MarkerSize',7,'LineWidth',1.8,'Color',cc); end
    end, end
    niceAxes(ax,tt{q},''); set(ax,'YTick',1:n,'YGrid','off','XGrid','on'); ylim(ax,[0.5 n+0.5]); if q==1, set(ax,'YTickLabel',nm(end:-1:1)); else, set(ax,'YTickLabel',{}); end
end
keyRow(f,{'clean sensing','noise + V2X loss + latency'},[st.blue;st.orange],[0.29 0.90 0.68 0.07]);
saveFigure(f,'fig8_closed_loop',[21 10]);
end
