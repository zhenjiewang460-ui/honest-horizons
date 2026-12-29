function figRmse(R,nm,ttl,out)
%FIGRMSE  RMSE against forecast horizon, one line per model, labelled at its end.
%   R models x 25, NM labels.
c = hhStyle(); col = [c.gray; c.orange; c.aqua; c.violet; c.blue]; h = (1:25)*0.2;
f = figure('visible',vis(out)); ax = axes('Parent',f,'Position',[0.09 0.16 0.60 0.73]); hold(ax,'on');
yy = R(:,25); [~,o] = sort(yy); mg = 0.045*max(yy)*1.05; for q = 2:numel(o), yy(o(q)) = max(yy(o(q)),yy(o(q-1))+mg*1.35); end
for k = 1:size(R,1)
    plot(ax,h,R(k,:),'Color',col(k,:),'LineWidth',2);
    plot(ax,5.12,yy(k),'o','MarkerSize',6,'MarkerFaceColor',col(k,:),'MarkerEdgeColor',col(k,:),'Clipping','off');
    text(5.24,yy(k),sprintf('%s  %.2f m',nm{k},R(k,25)),'Parent',ax,'Color',c.ink,'FontSize',10,'FontName','DejaVu Sans');
end
xlim(ax,[0 5]); ylim(ax,[0 1.05*max(R(:))]); niceAxes(ax,'Forecast horizon [s]','RMSE, longitudinal [m]',ttl);
if ~isempty(out), saveFigure(f,out,[18 10]); end
end
function v = vis(out), if isempty(out), v = 'on'; else, v = 'off'; end, end
