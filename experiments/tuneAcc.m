function T = tuneAcc()
%TUNEACC  The gain search behind condition 2 of ACCCONDITIONS (block B, 20 cars).
%   Writes every setting to results/dev_acc_grid.csv; the rule is in docs/PROTOCOL.md.
[a,b,c,d] = ndgrid([1.5 1.6 1.7],[0.12 0.2 0.3 0.4 0.55 0.7],[0.15 0.2 0.25 0.3 0.4],[2 2.5]);
G = [a(:) b(:) c(:) d(:); 1.5 0.12 0.6 2; 1.7 0.12 0.6 2]; T = tuneReactive('B',20,G); r = T.sum;
ok = r(:,7)>=1.5 & r(:,2)<=0.01 & r(:,5)<=2.0; [~,o] = sort(r(:,3)+10*~ok);
f = fopen(fullfile(projectRoot(),'results','dev_acc_grid.csv'),'w');
fprintf(f,'set_time_gap,k1,k2,s0,admissible,min_time_gap,share_below_0p9s,rms_jerk,strongest_braking,mean_time_gap,rms_accel,smallest_distance\n');
for i = o', fprintf(f,'%.2f,%.2f,%.2f,%.1f,%d,%s\n',G(i,:),ok(i),strjoin(arrayfun(@(x) sprintf('%.3f',x),r(i,:),'UniformOutput',false),',')); end
fclose(f); fprintf('%d settings, %d admissible, best: Tg %.2f k1 %.2f k2 %.2f s0 %.1f, rms jerk %.3f\n',size(G,1),sum(ok),G(o(1),:),r(o(1),3));
end
