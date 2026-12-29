function T = checkMirror()
%CHECKMIRROR  Did the coordinates restored from the public mirror change the result?
%   Block C was scored on positions rebuilt from global coordinates. The original
%   file became available later. The same frozen models are applied to both versions of the
%   same minutes. EXPLORATORY: a data check, no new verdict.
cfg0 = hhConfig(); root = projectRoot(); N = {'C','Corig'}; M = {'cv',0;'idm',4;'ridge',4;'gru',1;'gru',4};
f = fopen(fullfile(root,'results','check_mirror_C.csv'),'w'); fprintf(f,'version,model,leaders,windows,rmse1,rmse3,rmse5\n'); T = zeros(2,5);
for k = 1:2
    [~,~,cfg] = siteOf(N{k},cfg0); W = loadWindows(N{k},cfg0);
    for i = 1:size(M,1)
        d = dir(fullfile(root,'cache',sprintf('m1_%s_K%d_s*.mat',M{i,:}))); E2 = 0;
        for q = 1:numel(d), a = load(fullfile(root,'cache',d(q).name)); E2 = E2+(applyModel(a.M,W,cfg)-W.Y).^2/numel(d); end
        r = sqrt(mean(E2,1)); T(k,i) = r(25);
        s = sprintf('%s,%s,%d,%d,%.3f,%.3f,%.3f\n',N{k},M{i,:},numel(W.veh),r([5 15 25])); fprintf(f,'%s',s); fprintf('%s',s);
    end
end
fclose(f);
end
