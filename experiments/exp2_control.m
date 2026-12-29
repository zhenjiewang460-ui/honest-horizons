function exp2_control()
%EXP2_CONTROL  Is the causal reference condition of experiment 2 fair?
%   Replaces the Kalman filter by a one-sided parabola fit of the same length as
%   the zero-phase filters. If the audit gains came from "better smoothing" rather
%   than from future samples, this control would reproduce them.
cfg = hhConfig(); fid = fopen(fullfile(projectRoot(),'results','dev_filter_control.csv'),'w');
fprintf(fid,'inputs,model,rmse1,rmse2,rmse3,rmse4,rmse5,rmse_mean\n');
c = {'causal Kalman filter','causal',11;'one-sided fit 1.1 s','onesided',11;'one-sided fit 2.1 s','onesided',21;'zero-phase 1.1 s','leaky',11;'zero-phase 2.1 s','leaky',21};
for i = 1:size(c,1)
    for b = 1:2, n = {'A','B'}; [f,l] = siteOf(n{b},cfg); W{b} = blockWindows(f,cfg,l,c{i,3},c{i,2}); end %#ok<AGROW>
    M = fitModel('ridge',W{1},cfg,4,1); r = scoreRmse(applyModel(M,W{2},cfg),W{2}.Y,cfg);
    fprintf(fid,'%s,ridge,%s\n',c{i,1},strjoin(arrayfun(@(x) sprintf('%.3f',x),r,'UniformOutput',false),','));
    fprintf('%-22s %s\n',c{i,1},sprintf('%6.2f',r));
end
fclose(fid);
end
