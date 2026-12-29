function V = subWindows(W,i)
%SUBWINDOWS  Select windows by logical or linear index.
f = fieldnames(W); n = numel(W.veh);
for j = 1:numel(f)
    if size(W.(f{j}),1)==n, V.(f{j}) = W.(f{j})(i,:); else, V.(f{j}) = W.(f{j}); end
end
end
