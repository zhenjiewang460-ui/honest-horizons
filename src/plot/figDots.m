function figDots(G,rows,series,xl,ttl,out,fmt)
%FIGDOTS  Horizontal dot plot with 95 % intervals: rows x series.
%   G.m, G.lo, G.hi are rows x series.
c = hhStyle(); col = [c.blue; c.orange; c.aqua]; n = numel(rows); s = numel(series);
f = figure('visible',vis(out)); ax = axes('Parent',f,'Position',[0.30 0.19 0.64 0.57]); hold(ax,'on');
for i = 1:n
    for j = 1:s
        if isnan(G.m(i,j)), continue, end
        y = n-i+1+min(0.36,0.78/s)*((s+1)/2-j);
        line([G.lo(i,j) G.hi(i,j)],[y y],'Parent',ax,'Color',col(j,:),'LineWidth',1.8);
        plot(ax,G.m(i,j),y,'o','MarkerSize',7,'MarkerFaceColor',col(j,:),'MarkerEdgeColor','w');
        text(G.hi(i,j),y,['  ' sprintf(fmt,G.m(i,j))],'Parent',ax,'Color',c.ink,'FontSize',9,'FontName','DejaVu Sans');
    end
end
niceAxes(ax,xl,'',ttl); set(ax,'YTick',1:n,'YTickLabel',rows(end:-1:1),'YGrid','off','XGrid','on','XMinorGrid','off'); ylim(ax,[0.4 n+0.6]);
if s>1, keyRow(f,series,col,[0.30 0.89 0.64 0.07]); end
if ~isempty(out), saveFigure(f,out,[18 max(8,3+1.3*n)]); end
end
function v = vis(out), if isempty(out), v = 'on'; else, v = 'off'; end, end
