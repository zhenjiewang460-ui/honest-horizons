function v2_reverse()
%V2_REVERSE  Protocol V2, S6: train on I-80 (I1), test on I-80 (I3) and US-101 (C).
%   The first direction, train on US-101 (A), is evaluated next to it with the stored
%   models of V1 (seed 1), so that both rows use the same windows and code.
cfg = hhConfig(); root = projectRoot(); c = fullfile(root,'cache'); W = loadWindows('I1',cfg); K = {'cv',0;'ridge',4;'gru',4}; f = fopen(fullfile(root,'results','v2_transfer.csv'),'w');
fprintf(f,'model,train_block,test_block,windows,rmse1,rmse3,rmse5,bias5,rmse5_lo,rmse5_hi\n');
for i = 1:3
    g = fullfile(c,['v2_I1_' K{i,1} '.mat']); if exist(g,'file'), continue, end
    t = tic; M = fitModel(K{i,1},W,cfg,K{i,2},1); save(g,'M','-v7'); fprintf('%s trained on I1: %d windows, %.0f s\n',K{i,1},numel(W.veh),toc(t));
end
for te = {'C','I3'}
    [~,~,s] = siteOf(te{1},cfg); V = loadWindows(te{1},cfg);
    for i = 1:3
        for tr = {'A','I1'}
            g = fullfile(c,['v2_I1_' K{i,1} '.mat']); if strcmp(tr{1},'A'), g = fullfile(c,sprintf('m1_%s_K%d_s1.mat',K{i,1},K{i,2})); end
            T = load(g); D = applyModel(T.M,V,s)-V.Y; hhSeed(cfg.seed+2); ci = clusterBoot(D(:,25).^2,V.veh,300); r = scoreRmse(D,0*D,cfg);
            fprintf(f,'%s,%s,%s,%d,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f\n',K{i,1},tr{1},te{1},numel(V.veh),r([1 3 5]),mean(D(:,25)),ci);
            fprintf('%-6s trained on %-3s tested on %-3s RMSE 1/3/5 s %.2f %.2f %.2f m, bias at 5 s %+.2f m\n',K{i,1},tr{1},te{1},r([1 3 5]),mean(D(:,25)));
        end
    end
end
fclose(f);
end
