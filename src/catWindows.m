function W = catWindows(varargin)
%CATWINDOWS  Concatenate window structs; adds W.block (1,2,...) and a vehicle id
%   that is unique across blocks.
W = varargin{1}; W.block = ones(numel(W.veh),1); W.vid = W.veh+1e5;
f = fieldnames(W);
for b = 2:numel(varargin)
    B = varargin{b}; B.block = b*ones(numel(B.veh),1); B.vid = B.veh+b*1e5;
    for j = 1:numel(f)
        if size(B.(f{j}),1)==numel(B.veh), W.(f{j}) = [W.(f{j}); B.(f{j})]; 
        else, W.(f{j}) = W.(f{j})+B.(f{j}); end
    end
end
end
