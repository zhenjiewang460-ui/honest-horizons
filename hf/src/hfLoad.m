function [X,g] = hfLoad(kind,level)
%HFLOAD  Stored runs of one kind. G(i,:) = [block controller car], blocks as in the list below.
persistent Y
if isempty(Y), q = load(fullfile(projectRoot(),'hf','data','hf_traces.mat')); Y = q.X; end
if nargin<2, level = 0; end
X = Y(cellfun(@(r) strcmp(r.kind,kind) && r.level==level,Y)); B = {'B','C','C2','I1','I2','I3'};
g = zeros(numel(X),3); for i = 1:numel(X), g(i,:) = [find(strcmp(B,X{i}.block)) X{i}.ctrl X{i}.veh]; end
end
