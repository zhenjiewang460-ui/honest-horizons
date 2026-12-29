function v2_tails()
%V2_TAILS  Protocol V2, S7: where the forecast fails. GRU with four leaders, seed 1.
cfg = hhConfig(); root = projectRoot(); f = fopen(fullfile(root,'results','v2_tails.csv'),'w'); nm = regimeNames();
fprintf(f,'block,windows,rmse5,median5,p95,p99,max,share_sq_error_worst_1pct,worst1pct_vehicles,worst1pct_too_far,backwards_share,above_leader_share,regime_mostly_in_worst,regime_share_worst,regime_share_all\n');
T = load(fullfile(root,'cache','m1_gru_K4_s1.mat'));
for b = {'C','I1','I2','I3'}
    [~,~,s] = siteOf(b{1},cfg); W = loadWindows(b{1},cfg); P = applyModel(T.M,W,s); d = P(:,25)-W.Y(:,25); [e,o] = sort(abs(d)); n = numel(e); q = @(p) e(ceil(p*n));
    w = o(ceil(0.99*n)+1:end); g = regimeOf(W); r = accumarray(g(w),1,[5 1])/numel(w); a = accumarray(g,1,[5 1])/n; [~,k] = max(r./a);
    back = mean(min(diff([zeros(n,1) P],1,2),[],2)<-0.05);
    lead = isfinite(W.lY(:,1)); hit = mean(P(lead,25)>W.lY(lead,1)-W.lLen(lead,1)+5*max(W.lV(lead,1),0)+5);    % passes a leader that keeps its speed, by more than 5 m
    x = [sqrt(mean(d.^2)) q(0.5) q(0.95) q(0.99) e(end) sum(d(w).^2)/sum(d.^2) numel(unique(W.veh(w))) mean(d(w)>0) back hit];
    fprintf(f,'%s,%d,%.3f,%.3f,%.2f,%.2f,%.1f,%.3f,%d,%.3f,%.4f,%.4f,%s,%.3f,%.3f\n',b{1},n,x,nm{k},r(k),a(k));
    fprintf('%s: RMSE %.2f, median %.2f, 95 %% %.1f, 99 %% %.1f, max %.1f m | worst 1 %%: %.0f %% of the squared error, %d cars, forecast too far in %.0f %% | backwards %.2f %%, past a steady leader %.2f %% | regime %s %.0f %% (all windows %.0f %%)\n',b{1},x(1:5),100*x(6),x(7),100*x(8:10),nm{k},100*r(k),100*a(k));
end
fclose(f);
end
