function W = joinWindows(A,B)
%JOINWINDOWS  Stack two window structs of the same recording.
f = fieldnames(A); n = numel(A.veh);
for j = 1:numel(f)
    if size(A.(f{j}),1)==n, W.(f{j}) = [A.(f{j}); B.(f{j})]; else, W.(f{j}) = A.(f{j}); end
end
end
