function externalLoopTable()
%EXTERNALLOOPTABLE  All six controllers on C2 and on I-80 (pooled), both sensing cases.
%   Condition 6 is the repaired controller of hypothesis H8.
root = projectRoot(); [~,nm] = accConditions(); nm{6} = 'preview, GRU + 90 % bound, tuned fallback'; sn = {'clean','degraded'};
f = fopen(fullfile(root,'results','external_closedloop.csv'),'w'); D = {{'C2'},{'I1','I2','I3'}}; dn = {'US-101 unseen minutes','I-80 pooled'};
fprintf(f,'data,sensing,controller,runs,rms_jerk,mean_time_gap_s,share_below_0p9s,mean_smallest_distance_m,worst_smallest_distance_m,runs_below_1p5m,runs_with_contact\n');
for k = 1:2, for s = 1:2
    M = []; for i = 1:numel(D{k}), T = load(fullfile(root,'cache',['final_' D{k}{i} '.mat'])); M = [M; T.F.loop{s}.M]; end %#ok<AGROW>
    for m = 1:6
        a = mean(M(:,:,m),1); t = sprintf('%s,%s,"%s",%d,%.3f,%.3f,%.4f,%.2f,%.2f,%d,%d\n',dn{k},sn{s},nm{m},size(M,1),a([3 5 2 7]),min(M(:,7,m)),sum(M(:,7,m)<1.5),sum(M(:,7,m)<=0)); fprintf(f,'%s',t); fprintf('%s',t);
    end
end, end
fclose(f);
end
