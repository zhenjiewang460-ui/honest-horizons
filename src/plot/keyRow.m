function keyRow(f,labels,col,pos)
%KEYROW  Colour key in one row, drawn as a small axes (same look in every version).
c = hhStyle(); a = axes('Parent',f,'Position',pos,'Visible','off'); hold(a,'on'); x = 0;
for i = 1:numel(labels)
    plot(a,x,0.5,'o','MarkerSize',7,'MarkerFaceColor',col(i,:),'MarkerEdgeColor','w');
    text(x+1.2,0.5,labels{i},'Parent',a,'Color',c.ink,'FontSize',10,'FontName','DejaVu Sans'); x = x+5+numel(labels{i});
end
xlim(a,[-1 60]); ylim(a,[0 1]); set(a,'Visible','off');
end
