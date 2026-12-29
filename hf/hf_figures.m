function hf_figures()
%HF_FIGURES  Three figures of the add-on, drawn from hf/results and hf/src/hfTwins.m.
d = fullfile(projectRoot(),'hf','results'); c = hhStyle(); hf = hfCandidates(); fn = 'DejaVu Sans'; t = (1:600)'/10;
% 1 synthetic pairs
T = hfTwins(); f = figure('visible','off'); tt = {'Two jolts','Lasting slight jerk','Jolt right after a rough phase','Same jolt after 13 s of calm'}; k = [1 2 5 6];
for i = 1:4
    m = hfMetrics(T(k(i)).j,hf.Ts,hf); a = axes('Parent',f,'Position',[0.08+0.49*mod(i-1,2) 0.60-0.47*(i>2) 0.42 0.27]); plot(a,t,T(k(i)).j,'Color',c.blue,'LineWidth',1.2);
    xl = ''; if i>2, xl = 'time [s]'; end, yl = ''; if mod(i,2), yl = 'jerk [m/s^3]'; end, niceAxes(a,xl,yl,tt{i}); xlim(a,[0 60]); ylim(a,[-3.4 5]); set(a,'YTick',-3:3:3);
    text(1,4.2,sprintf('rms %.2f,  above 0.3: %.0f %% of time,  jolts: %.0f',m(1),100*m(2),m(10)),'Parent',a,'Color',c.ink,'FontSize',9,'FontName',fn);
end
put(f,'hf1_same_rms',[21 13]);
% 2 lasting jerk against jolts, and the exponent
M = tab(fullfile(d,'ride_metrics.csv')); cn = {'reactive','preview, accepted','preview, guard off'}; col = [c.gray;c.orange;c.blue]; g = {'US-101, C and C2','I-80'}; mk = {'o','s'};
f = figure('visible','off'); a = axes('Parent',f,'Position',[0.09 0.17 0.37 0.60]); hold(a,'on'); dn = {'US-101','I-80'};
for s = 1:2, for m = 1:3, r = pick(M,{g{s},cn{m}}); x = 100*num(r{6}); y = num(r{14}); plot(a,x,y,mk{s},'MarkerSize',9,'MarkerFaceColor',col(m,:),'MarkerEdgeColor','w'); text(x+1.6,y+0.035*((m==2 && s==1)-(m==3 && s==2)),dn{s},'Parent',a,'Color',c.ink2,'FontSize',9,'FontName',fn); end, end
niceAxes(a,'time with |jerk| above 0.3 m/s^3 [%]','jolts above 2 m/s^3 per minute','Lasting jerk against jolts'); set(a,'XGrid','on'); xlim(a,[20 65]); yl = ylim(a); ylim(a,[0 yl(2)*1.05]);
E = tab(fullfile(d,'ride_exponents.csv')); p = cellfun(@num,E{1}(4:end)); a = axes('Parent',f,'Position',[0.58 0.17 0.38 0.60]); hold(a,'on'); lw = [2.4 1];
for s = 1:2, for m = 2:3, r = pick(E,{g{s},cn{m},'ratio to reactive'}); y = cellfun(@num,r(4:end)); plot(a,p,y,'-','Color',col(m,:),'LineWidth',lw(s)); text(p(end)+0.15,y(end),dn{s},'Parent',a,'Color',c.ink2,'FontSize',9,'FontName',fn); end, end
line([1 12],[1 1],'Parent',a,'Color',c.ink2,'LineWidth',1); niceAxes(a,'exponent (2 = rms, 4 = fourth power)','generalised mean, reactive = 1','US-101: the ranking turns'); xlim(a,[1 13.8]); set(a,'XTick',2:2:12);
keyRow(f,cn,col,[0.08 0.90 0.88 0.07]); put(f,'hf2_lasting_or_jolts',[21 10]);
% 3 warning
W = tab(fullfile(d,'warning_main.csv')); f = figure('visible','off'); mn = {'jerk now','leader now','constant speed','constant acceleration','GRU','GRU with interval','true future (yardstick)'}; cc = {'reactive','preview, accepted'};
for s = 1:2, a = axes('Parent',f,'Position',[0.28+0.36*(s-1) 0.17 0.32 0.60]); hold(a,'on');
    for m = 1:7, r = pick(W,{'amended','all test runs',cc{s},mn{m}}); y = 8-m; v = cellfun(@num,r(5:end)); q = c.blue;
        line(v([4 5]),[y y]+0.16,'Parent',a,'Color',q,'LineWidth',1.8); plot(a,v(3),y+0.16,'o','MarkerSize',7,'MarkerFaceColor',q,'MarkerEdgeColor','w');
        line(v([7 8]),[y y]-0.16,'Parent',a,'Color',c.orange,'LineWidth',1.8); plot(a,v(6),y-0.16,'o','MarkerSize',7,'MarkerFaceColor',c.orange,'MarkerEdgeColor','w'); plot(a,v(13),y+0.16,'x','MarkerSize',8,'Color',c.ink,'LineWidth',1.5); end
    line([0.5 0.5],[0.4 7.6],'Parent',a,'Color',c.ink2,'LineStyle','--'); niceAxes(a,'share','',cc{s}); set(a,'YTick',1:7,'YGrid','off','XGrid','on'); if s==1, set(a,'YTickLabel',mn(7:-1:1)); else, set(a,'YTickLabel',{}); end, xlim(a,[0 1]); ylim(a,[0.4 7.6]); set(a,'XTick',0:0.25:1); end
keyRow(f,{'recall','precision','cross: recall by chance'},[c.blue;c.orange;1 1 1],[0.28 0.90 0.70 0.07]); put(f,'hf3_warning',[21 11]);
end
function C = tab(f), h = fopen(f); C = {}; while true, l = fgetl(h); if ~ischar(l), break, end, q = regexp(l,'"[^"]*"|[^,]+','match'); C{end+1} = strrep(q,'"',''); end, fclose(h); end %#ok<AGROW>
function r = pick(C,k), for i = 1:numel(C), if isequal(C{i}(1:numel(k)),k), r = C{i}; return, end, end, error('row %s not found',k{1}); end
function x = num(s), x = str2double(s); end
function put(f,name,wh)
% Like SAVEFIGURE, but into hf/figures. Octave draws a PDF first, because its PNG driver has poor fonts.
o = fullfile(projectRoot(),'hf','figures',name); set(f,'PaperUnits','centimeters','PaperSize',wh,'PaperPosition',[0 0 wh],'Color','w','InvertHardcopy','off');
if exist('OCTAVE_VERSION','builtin'), h = findall(f,'Type','line'); for i = 1:numel(h), set(h(i),'MarkerSize',0.5*get(h(i),'MarkerSize')); end, 
    print(f,[o '.pdf'],'-dpdfcairo'); system(sprintf('pdftoppm -r 180 -png -singlefile "%s.pdf" "%s"',o,o)); delete([o '.pdf']); else, print(f,[o '.png'],'-dpng','-r180'); end
close(f); fprintf('figure written: hf/figures/%s.png\n',name);
end
