function saveFigure(f,name,wh)
%SAVEFIGURE  Write a figure to figures/NAME.png with WH = [width height] in cm.
file = fullfile(projectRoot(),'figures',[name '.png']);
set(f,'PaperUnits','centimeters','PaperSize',wh,'PaperPosition',[0 0 wh],'Color','w','InvertHardcopy','off');
print(f,file,'-dpng','-r180'); close(f);
fprintf('figure written: figures/%s.png\n',name);
end
