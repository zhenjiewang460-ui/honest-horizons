function hf2_figures()
%HF2_FIGURES  Three figures, drawn from hf2/results and the invented pairs.
d = fullfile(projectRoot(),'hf2','results'); c = hhStyle(); q = hf2Candidates(); fn = 'DejaVu Sans'; t = (1:1200)'/10;
% 1 pairs
T = hf2Pairs(); f = figure('visible','off'); tt = {'Shaking before the jolts','The same shaking after them','Long pause first','Long pause last'};
for i = 1:4
    j = T(i).j; V = hf2Events(j,q); [M,S] = hf2Startle(j,V,q); B = hf2Recurrence(V,q); m = hfMetrics(j,q.Ts,q);
    a = axes('Parent',f,'Position',[0.08+0.49*mod(i-1,2) 0.60-0.47*(i>2) 0.42 0.27]); plot(a,t,j,'Color',c.blue,'LineWidth',1.2);
    xl = ''; if i>2, xl = 'time [s]'; end, yl = ''; if mod(i,2), yl = 'jerk [m/s^3]'; end, niceAxes(a,xl,yl,tt{i}); xlim(a,[0 120]); ylim(a,[-3.4 5]); set(a,'YTick',-3:3:3,'XTick',0:20:120);
    text(2,4.2,sprintf('rms %.2f,  jolts: %d,  A context: %.2f,  B: %.2f',m(1),size(V,1),sum(M.*S),sum(B)),'Parent',a,'Color',c.ink,'FontSize',9,'FontName',fn);
end
put(f,'hf2_1_pairs',[21 13]);
% 2 all combinations
A = tab(fullfile(d,'multiverse_A.csv')); B = tab(fullfile(d,'multiverse_B.csv')); f = figure('visible','off'); rn = {'US-101','I-80'}; col = [c.orange;c.blue]; lim = [1.5 2 3]; tt = {'A: startle against the background','B: recurrence'};
for p = 1:2, a = axes('Parent',f,'Position',[0.09+0.49*(p-1) 0.17 0.40 0.60]); hold(a,'on'); if p==1, X = A; k = 9; else, X = B; k = 6; end
    y0 = [0.3 12]; line([0.5 3.5],[0 0],'Parent',a,'Color',c.ink2,'LineWidth',1);
    for r = 1:2, for h = 1:3, v = []; for i = 2:numel(X), if strcmp(X{i}{1},rn{r}) && str2double(X{i}{2})==lim(h), v(end+1) = str2double(X{i}{k}); end, end %#ok<AGROW>
        x = h+0.28*(r-1.5); if all(isinf(v)), text(x-0.05,log2(8.6),'US-101: only preview','Parent',a,'Color',c.ink2,'FontSize',9,'FontName',fn,'HorizontalAlignment','right'); continue, end
        line([x x],log2([min(v) max(v)]),'Parent',a,'Color',col(r,:),'LineWidth',7); plot(a,x,log2(median(v)),'o','MarkerSize',9,'MarkerFaceColor','w','MarkerEdgeColor',col(r,:),'LineWidth',1.5); end, end
    yl = ''; if p==1, yl = 'preview / reactive'; end, niceAxes(a,'a jolt begins above [m/s^3]',yl,tt{p}); set(a,'XTick',1:3,'XTickLabel',{'1.5','2 (main)','3'},'YTick',log2([0.5 1 2 4 8]),'YTickLabel',{'0.5','1','2','4','8'}); xlim(a,[0.5 3.5]); ylim(a,log2(y0));
end
keyRow(f,{'US-101','I-80','circle: median of all combinations'},[col;1 1 1],[0.08 0.90 0.88 0.07]); put(f,'hf2_2_combinations',[21 10]);
% 3 forecast needed
N = tab(fullfile(d,'need.csv')); f = figure('visible','off'); cn = {'reactive','preview, accepted'}; col = [c.blue;c.orange];
for p = 1:2, a = axes('Parent',f,'Position',[0.09+0.49*(p-1) 0.17 0.40 0.60]); hold(a,'on'); v = zeros(5,3); n = 0; for i = 2:numel(N), if strcmp(N{i}{1},'3 to 5 s') && strcmp(N{i}{2},cn{p}), n = n+1; v(n,:) = [str2double(N{i}{3}) str2double(N{i}{6}) str2double(N{i}{7})]; end, end
    line([0 100],[0.5 0.5],'Parent',a,'Color',c.ink2,'LineStyle','--'); for m = 1:2, plot(a,v(:,1),v(:,m+1),'o-','Color',col(m,:),'LineWidth',2,'MarkerSize',8,'MarkerFaceColor',col(m,:),'MarkerEdgeColor','w'); end
    yl = ''; if p==1, yl = 'share'; end, niceAxes(a,'share of the GRU error that is left [%]',yl,cn{p}); xlim(a,[-4 104]); ylim(a,[0 1]); set(a,'XTick',0:25:100,'YTick',0:0.25:1);
end
keyRow(f,{'recall','precision'},col,[0.08 0.90 0.50 0.07]); put(f,'hf2_3_forecast_needed',[21 10]);
end
function C = tab(f), h = fopen(f); C = {}; while true, l = fgetl(h); if ~ischar(l), break, end, q = regexp(l,'"[^"]*"|[^,]+','match'); C{end+1} = strrep(q,'"',''); end, fclose(h); end %#ok<AGROW>
function put(f,name,wh)
% Into hf2/figures. Octave draws a PDF first, because its PNG driver has poor fonts.
o = fullfile(projectRoot(),'hf2','figures',name); set(f,'PaperUnits','centimeters','PaperSize',wh,'PaperPosition',[0 0 wh],'Color','w','InvertHardcopy','off');
if exist('OCTAVE_VERSION','builtin'), h = findall(f,'Type','line'); for i = 1:numel(h), set(h(i),'MarkerSize',0.5*get(h(i),'MarkerSize')); end
    print(f,[o '.pdf'],'-dpdfcairo'); system(sprintf('pdftoppm -r 180 -png -singlefile "%s.pdf" "%s"',o,o)); delete([o '.pdf']); else, print(f,[o '.png'],'-dpng','-r180'); end
close(f); fprintf('figure written: hf2/figures/%s.png\n',name);
end
