function hf_collect()
%HF_COLLECT  Join hf/data/part_*.mat to hf/data/hf_traces.mat (only what the analysis needs).
d = fullfile(projectRoot(),'hf','data'); F = dir(fullfile(d,'part_*.mat')); X = {};
for i = 1:numel(F), q = load(fullfile(d,F(i).name)); X = [X q.X]; end %#ok<AGROW>
for i = 1:numel(X), r = X{i}; r.trust = uint8(r.trust); r.fault = uint8(r.fault); r = rmfield(r,intersect(fieldnames(r),{'cmd','vL','tau','v','gap'})); if isempty(r.q), r.aT = []; end, X{i} = r; end
k = cellfun(@(r) sprintf('%s%s%02d%06d%d',r.kind,r.block,r.level,r.veh,r.ctrl),X,'UniformOutput',false); [k,i] = unique(k); assert(numel(k)==numel(X),'a run is stored twice, delete old part_*.mat files');
X = X(i); save(fullfile(d,'hf_traces.mat'),'X','-v7'); fprintf('%d runs stored\n',numel(X));
end
