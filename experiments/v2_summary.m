function v2_summary()
%V2_SUMMARY  Tables of the closed-loop stress tests S1-S5 from the parts in cache/.
%   Distances are true bumper distances over the WHOLE run, unlike V1 (from 4 s on).
root = projectRoot(); c = fullfile(root,'cache'); cfg = hhConfig(); h = fopen(fullfile(root,'results','v2_ablation.csv'),'w');
fprintf(h,'set,tracks,controller,runs,contacts,below_1p5m,mean_smallest_m,worst_smallest_m,rms_jerk,mean_time_gap_s,contacts_from4s,below_1p5m_from4s\n'); Q = {'C2',{'C2'};'I-80',{'I1','I2','I3'}};
for q = 1:2
    M = []; F = []; for b = Q{q,2}, [T,v] = parts(c,'ablation',b{1},'none',0); S = loadBlock(siteOf(b{1},cfg)); M = cat(1,M,T.M); F = [F;ismember(v,unique(S.veh(trackingFault(S))))]; end %#ok<AGROW>
    for w = {'all','without tracking faults','with tracking faults'}
        k = true(size(F)); if strncmp(w{1},'without',7), k = ~F; elseif strncmp(w{1},'with ',5), k = F>0; end
        fprintf('%s, %s: %d runs\n%-34s contact  <1.5 m  mean   worst  jerk  time gap | from 4 s: contact <1.5 m\n',Q{q,1},w{1},sum(k),'');
        for m = 1:numel(T.names)
            X = M(k,:,m); r = [size(X,1) sum(X(:,8)<=0) sum(X(:,8)<1.5) mean(X(:,8)) min(X(:,8)) mean(X(:,3)) mean(X(:,5)) sum(X(:,7)<=0) sum(X(:,7)<1.5)];
            fprintf(h,'%s,%s,"%s",%d,%d,%d,%.3f,%.3f,%.3f,%.3f,%d,%d\n',Q{q,1},w{1},strtrim(T.names{m}),r); fprintf('%-34s %4d %7d  %6.2f %6.2f  %5.3f  %5.2f    | %14d %6d\n',T.names{m},r(2:9));
        end
    end
end
fclose(h); guardTable(root,c);
h = fopen(fullfile(root,'results','v2_events.csv'),'w'); fprintf(h,'event,level,controller,runs,contacts,below_1p5m,mean_smallest_after_m,worst_smallest_after_m,mean_contact_speed_mps\n');
E = {'brake',2;'brake',4;'brake',6;'brake',8;'cutin',4.5};
for i = 1:5
    if isempty(dir(fullfile(c,sprintf('v2_events_C_%s%g_*.mat',E{i,:})))), continue, end
    T = parts(c,'events','C',E{i,:}); if strcmp(E{i,1},'cutin'), g = T.M(:,11,1)>0; fprintf('cut-in: %d runs, in %d the car already overlaps at once and no controller can avoid it (left out)\n',numel(g),sum(~g)); T.M = T.M(all(T.M(:,11,:)>0,3),:,:); end
    for m = 1:numel(T.names)
        X = T.M(:,:,m); s = X(X(:,10)>0,10); if isempty(s), s = 0; end, r = [size(X,1) sum(X(:,9)<=0) sum(X(:,9)<1.5) mean(X(:,9)) min(X(:,9)) mean(s)];
        fprintf(h,'%s,%g,"%s",%d,%d,%d,%.3f,%.3f,%.2f\n',E{i,:},strtrim(T.names{m}),r); fprintf('%s %g  %-34s runs %d contacts %d <1.5 m %d mean %.2f worst %.2f contact speed %.1f m/s\n',E{i,:},T.names{m},r);
    end
end
fclose(h);
end
function guardTable(root,c)
% exploratory: price and gain of the guard, all metrics of H8 and all events
h = fopen(fullfile(root,'results','v2_guard.csv'),'w'); fprintf(h,'set,controller,runs,contacts,smallest_after_or_whole_m,mean_contact_speed_mps,rms_jerk,mean_time_gap_s,share_below_0p9s\n');
Q = {'C2','none',0;'I-80','none',0;'C','brake',2;'C','brake',4;'C','brake',6;'C','brake',8;'C','cutin',4.5};
for q = 1:7
    b = Q(q,1); if q==2, b = {'I1','I2','I3'}; end, M = []; for k = 1:numel(b), if isempty(dir(fullfile(c,sprintf('v2_guard_%s_%s%g_*.mat',b{k},Q{q,2:3})))), return, end, T = parts(c,'guard',b{k},Q{q,2:3}); M = cat(1,M,T.M); end %#ok<AGROW>
    for m = 1:2
        X = M(:,:,m); d = X(:,8+(q>2)); s = X(X(:,10)>0,10); if isempty(s), s = 0; end, r = [size(X,1) sum(d<=0) min(d) mean(s) mean(X(:,3)) mean(X(:,5)) mean(X(:,2))];
        fprintf(h,'%s %s %g,"%s",%d,%d,%.3f,%.2f,%.3f,%.3f,%.4f\n',Q{q,:},T.names{m},r); fprintf('guard: %-4s %s %g %-36s runs %d contacts %d smallest %.2f contact speed %.1f jerk %.3f time gap %.2f below 0.9 s %.3f\n',Q{q,:},T.names{m},r);
    end
end
fclose(h);
end
function [T,v] = parts(c,set,name,kind,level)
f = dir(fullfile(c,sprintf('v2_%s_%s_%s%g_*.mat',set,name,kind,level))); M = []; v = []; for i = 1:numel(f), A = load(fullfile(c,f(i).name)); T = A.T; M = cat(1,M,T.M); v = [v;T.veh]; end %#ok<AGROW>
T.M = M;
end
