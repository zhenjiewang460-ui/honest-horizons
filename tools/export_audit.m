function export_audit(outDir)
%EXPORT_AUDIT  Write windows, inputs and network weights for audit_independent.py.
%   Needs data/processed and the trained models in cache/ (RUN_ALL). Checker only.
cfg0 = hhConfig(); root = projectRoot();
for nm = {'Corig','I1','I3'}
    name = nm{1}; W = loadWindows(name,cfg0); [file,~,cfg] = siteOf(name,cfg0); S = loadBlock(file); X = struct();
    X.veh = W.veh; X.y0 = W.y0; X.v0 = W.v0; X.Y = W.Y; X.frame = S.frame(W.row); X.t0ms = S.t0ms;
    for s = 1:3
        T = load(fullfile(root,'cache',sprintf('m1_gru_K4_s%d.mat',s))); X.P{s} = applyModel(T.M,W,cfg); X.N{s} = T.M.G;
        if s==1, [Q,Z] = gruInputs(T.M,W,cfg); X.Q = single(Q); X.Z = Z; end
    end
    save(fullfile(outDir,['audit_' name '.mat']),'-struct','X','-v7');
end
end
