function O = hf2_warning()
%HF2_WARNING  A warning in the window the author prefers, 3 to 5 s ahead (HW1, docs/PROTOCOL_HF2.md).
%   Same stored look-ahead, same functions and same way to set the threshold as in V2.4-HF. The
%   first rows repeat HF3 (1 to 4 s). The fourth window was added after the results (amendment 2). Nothing here shows that a warning reduces fright.
c = hf2Candidates(); [X,g] = hfLoad('none'); k = g(:,2)<3; X = X(k); g = g(k,:); hhSeed(12);
mn = {'jerk now','leader now','constant speed','constant acceleration','GRU','GRU with interval','true future (yardstick)'}; cn = {'reactive','preview, accepted'};
W = {'HF3 again: 1 to 4 s',1,4,1;'3 to 5 s',3,5,1;'3 to 5 s, strict',3,5,0;'expected 3 to 4 s, right 3 to 5 s',3,4,1;'2 to 5 s',2,5,1}; f = fopen(fullfile(projectRoot(),'hf2','results','warning.csv'),'w');
fprintf(f,'window,controller,score,threshold from B,jolts,recall,recall low,recall high,precision,precision low,precision high,chance recall,p of chance,warnings per min,false alarms per min,false alarms per right warning,share of time under warning,median lead [s],right warnings 3 to 5 s ahead\n');
for w = 1:5, for a = 1:2, for m = 1:7
    r = hf2Warn(X,g,a,m,W{w,2},W{w,3},W{w,4},c,[]); N = r.N; b = randi(size(N,1),size(N,1),1000); q = @(y) reshape(N(b,y),size(b)); R = sort(sum(q(2))./max(sum(q(1)),1)); P = sort(sum(q(4))./max(sum(q(3)),1));
    in = mean(r.lead>=3-1e-9 & r.lead<=5+1e-9); if isempty(r.lead), in = NaN; md = NaN; else, md = median(r.lead); end
    fprintf(f,'"%s","%s","%s",%.2f,%d,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.2f,%.2f,%.1f,%.3f,%.1f,%.2f\n',W{w,1},cn{a},mn{m},r.th,r.n(1),r.recall,R([25 976]),r.precision,P([25 976]),r.chance,r.p,r.n(3)/r.n(6),r.falsePerMin,(r.n(3)-r.n(4))/max(r.n(4),1),r.n(3)*(W{w,3}+W{w,4})/60/r.n(6),md,in);
    O.r(w,a,m,:) = [r.recall r.precision r.chance r.p];
end, end, end
fclose(f); f = fopen(fullfile(projectRoot(),'hf2','results','warning_curve.csv'),'w'); fprintf(f,'controller,score,threshold,recall,precision,warnings per min,false alarms per min\n');
for a = 1:2, for m = [3 5 6 7], for y = [0.1:0.1:3 3.25:0.25:8], r = hf2Warn(X,g,a,m,3,5,1,c,y); fprintf(f,'"%s","%s",%.2f,%.3f,%.3f,%.2f,%.2f\n',cn{a},mn{m},y,r.recall,r.precision,r.n(3)/r.n(6),r.falsePerMin); end, end, end
fclose(f);
end
