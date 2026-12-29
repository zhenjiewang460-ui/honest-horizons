function figSpaceTime(S,W,P,half,i,lane,tl,out)
%FIGSPACETIME  Recorded traffic of one lane with one forecast fan drawn into it.
%   S block, W windows, P/HALF forecasts and interval half-widths, I window index.
c = hhStyle(); f = figure('visible',vis(out)); ax = axes('Parent',f,'Position',[0.11 0.15 0.86 0.75]); hold(ax,'on');
seg = unique(S.seg(S.lane==lane & S.t>=tl(1) & S.t<=tl(2)));
for q = seg(:)'
    r = find(S.seg==q & S.lane==lane & S.t>=tl(1) & S.t<=tl(2)); r = r(1:5:end);
    y = S.y(r); y([false; diff(S.t(r))>0.6]) = NaN;
    plot(ax,S.t(r),y,'Color',c.gray,'LineWidth',0.7);
end
t0 = W.t0(i); y0 = W.y0(i); h = [0 (1:25)*0.2]; p = [0 P(i,:)]; w = [0 half(i,:)];
patch('Parent',ax,'XData',[t0+h fliplr(t0+h)],'YData',y0+[p-w fliplr(p+w)],'FaceColor',c.blueL,'EdgeColor',c.blue,'LineWidth',0.5);
r = find(S.veh==W.veh(i)); a = r(S.t(r)<=t0 & S.t(r)>=t0-3); b = r(S.t(r)>=t0 & S.t(r)<=t0+5);
plot(ax,S.t(a),S.y(a),'Color',c.ink,'LineWidth',2.4);
plot(ax,t0+h,y0+p,'Color',c.blue,'LineWidth',2);
plot(ax,S.t(b),S.y(b),'--','Color',c.orange,'LineWidth',2);
plot(ax,t0+h,y0+W.v0(i)*h,':','Color',c.ink2,'LineWidth',1.6);
xlim(ax,tl); ylim(ax,[max(0,y0-90) min(640,y0+110)]);
niceAxes(ax,'Time [s]','Position along the road [m]',sprintf('US-101, lane %d: observed 3 s, forecast 5 s with 90 %% interval',lane));
k = [plot(ax,NaN,NaN,'Color',c.ink,'LineWidth',2.4) plot(ax,NaN,NaN,'Color',c.blue,'LineWidth',2) plot(ax,NaN,NaN,'--','Color',c.orange,'LineWidth',2) plot(ax,NaN,NaN,':','Color',c.ink2,'LineWidth',1.6)];
legend(k,{'observed','GRU forecast + interval','what happened','constant speed'},'Location','southeast','FontSize',10,'Color','w','EdgeColor','w');
if ~isempty(out), saveFigure(f,out,[18 11]); end
end
function v = vis(out), if isempty(out), v = 'on'; else, v = 'off'; end, end
