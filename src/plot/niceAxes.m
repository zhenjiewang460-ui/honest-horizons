function niceAxes(ax,xl,yl,tt)
%NICEAXES  Recessive axes, light horizontal grid, left-aligned title.
c = hhStyle();
set(ax,'Box','off','TickDir','out','FontSize',c.fs,'XColor',c.ink2,'YColor',c.ink2,'YGrid','on','GridColor',c.grid,'GridAlpha',1,'Layer','bottom','LineWidth',0.75,'FontName','DejaVu Sans');
xlabel(ax,xl,'Color',c.ink2,'FontSize',c.fs); ylabel(ax,yl,'Color',c.ink2,'FontSize',c.fs);
if nargin>3, title(ax,tt,'Color',c.ink,'FontSize',c.fs+1,'FontWeight','bold'); end
end
