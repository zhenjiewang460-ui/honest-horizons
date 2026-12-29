function D = regimeDummies(g)
%REGIMEDUMMIES  One column per regime except the last.
D = double([g==1 g==2 g==3 g==4]);
end
