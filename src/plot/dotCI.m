function h = dotCI(ax,x,y,ci,col,filled)
%DOTCI  Point estimate with a 95 % interval.
line(ax,[x x],ci,'Color',col,'LineWidth',1.6);
if filled, fc = col; else, fc = [1 1 1]; end
h = line(ax,x,y,'LineStyle','none','Marker','o','MarkerSize',7,'MarkerFaceColor',fc,'MarkerEdgeColor',col,'LineWidth',1.6);
end
