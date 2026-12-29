function make_v2_figure()
%MAKE_V2_FIGURE  Comfort in recorded traffic and distance under injected braking.
root = projectRoot(); c = hhStyle(); col = [c.gray;c.blue;c.orange]; nm = {'reactive, tuned','GRU + bound (V1)','GRU + bound + guard (V2)'};
X = readTable(fullfile(root,'results','v2_events.csv')); G = readTable(fullfile(root,'results','v2_guard.csv')); A = readTable(fullfile(root,'results','v2_ablation.csv')); b = [2 4 6 8]; n = zeros(3,4); j = zeros(3,2);
for i = 1:4
    n(1,i) = pick(X,{'brake',sprintf('%d',b(i)),'reactive, tuned'},8); k = {'brake',sprintf('%d',b(i)),'repaired (GRU + bound + fallback)'}; n(2,i) = pick(X,k,8); q(i) = pick(X,k,5); %#ok<AGROW>
    n(3,i) = pick(G,{sprintf('C brake %d',b(i)),'V2: GRU + bound + fallback + guard'},5);
end
s = {'C2','I-80'}; for i = 1:2, j(1,i) = pick(A,{s{i},'all','reactive, tuned'},9); j(2,i) = pick(A,{s{i},'all','repaired (GRU + bound + fallback)'},9); j(3,i) = pick(G,{[s{i} ' none 0'],'V2: GRU + bound + fallback + guard'},7); end
f = figure('visible','off'); a1 = axes('Parent',f,'Position',[0.11 0.17 0.34 0.58]); hold(a1,'on');
for m = 1:3, for i = 1:2, y = 3-i+0.22*(2-m); plot(a1,j(m,i),y,'o','MarkerSize',8,'MarkerFaceColor',col(m,:),'MarkerEdgeColor','w'); text(j(m,i)+0.02,y,sprintf('%.2f',j(m,i)),'Parent',a1,'Color',c.ink,'FontSize',9,'FontName','DejaVu Sans'); end, end
niceAxes(a1,'rms jerk [m/s^3], lower is smoother','','Recorded traffic, 150 runs'); set(a1,'YTick',1:2,'YTickLabel',{'I-80','US-101'},'YGrid','off','XGrid','on'); xlim(a1,[0 0.8]); ylim(a1,[0.5 2.5]);
a2 = axes('Parent',f,'Position',[0.56 0.17 0.40 0.58]); hold(a2,'on'); for m = 1:3, plot(a2,b,n(m,:),'-o','Color',col(m,:),'LineWidth',2,'MarkerSize',8,'MarkerFaceColor',col(m,:),'MarkerEdgeColor','w'); end
niceAxes(a2,'invented braking of the leader to a stop [m/s^2]','smallest distance [m]','Injected emergency, worst of 55 runs'); set(a2,'XTick',b); xlim(a2,[1.5 8.5]); ylim(a2,[-3 2.5]);
line([1.5 8.5],[0 0],'Parent',a2,'Color',c.ink2,'LineWidth',1); text(1.6,-0.28,'contact','Parent',a2,'Color',c.ink2,'FontSize',9,'FontName','DejaVu Sans');
for i = 2:4, text(b(i),n(2,i)-0.42,sprintf('%d runs',q(i)),'Parent',a2,'Color',c.ink,'FontSize',9,'HorizontalAlignment','center','FontName','DejaVu Sans'); end
keyRow(f,nm,col,[0.08 0.88 0.88 0.07]); saveFigure(f,'fig11_v2_emergency',[21 8.5]);
end
function C = readTable(f)
% rows of a CSV file as cell arrays of text, quotes respected
h = fopen(f); C = {}; while true, l = fgetl(h); if ~ischar(l), break, end, q = regexp(l,'"[^"]*"|[^,]+','match'); C{end+1} = strrep(q,'"',''); end, fclose(h); %#ok<AGROW>
end
function v = pick(C,key,a)
v = NaN; for i = 1:numel(C), if numel(C{i})>=numel(key) && isequal(C{i}(1:numel(key)),key), v = str2double(C{i}{a}); return, end, end
end
