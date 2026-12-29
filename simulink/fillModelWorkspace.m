function fillModelWorkspace(mdl,V)
%FILLMODELWORKSPACE  Store the fields of V as variables in the model workspace.
w = get_param(mdl,'ModelWorkspace'); f = fieldnames(V);
for i = 1:numel(f), assignin(w,f{i},V.(f{i})); end
end
