function v2_chooseGuard()
%V2_CHOOSEGUARD  Apply the rule of docs/PROTOCOL_V2.md to the runs on block B.
%   The stored tables results/v2_guard_choice_1..3.csv belong to the three designs. The
%   code contains the third one; the first two are described in the protocol.
root = projectRoot(); c = fullfile(root,'cache'); [~,N] = v2Controllers('tune'); h = fopen(fullfile(root,'results','v2_guard_choice_3.csv'),'w'); E = {'none0','brake2','brake4','brake6','brake8','cutin4.5'};
fprintf(h,'controller,contacts_brake2,contacts_brake4,contacts_brake6,contacts_brake8,contacts_cutin,worst_after_brake2,worst_after_brake4,worst_after_brake6,worst_after_brake8,worst_after_cutin,recorded_smallest_m,recorded_rms_jerk,recorded_time_gap_s,admissible\n');
for i = 1:6, f = dir(fullfile(c,['v2_tune_B_' E{i} '_*.mat'])); M{i} = []; for k = 1:numel(f), A = load(fullfile(c,f(k).name)); M{i} = cat(1,M{i},A.T.M); end, end %#ok<AGROW>
fprintf('block B, %d recorded runs\n%-16s contacts at 2 4 6 8 m/s^2, cut-in | smallest distance after the event   | recorded: smallest, jerk, time gap\n',size(M{1},1),'guard');
for m = 1:numel(N)
    for i = 1:5, n(m,i) = sum(M{i+1}(:,9,m)<=0); w(m,i) = min(M{i+1}(:,9,m)); end %#ok<AGROW>
    r(m,:) = [min(M{1}(:,8,m)) mean(M{1}(:,3,m)) mean(M{1}(:,5,m))]; ok(m) = m>2 && all(n(m,:)<=n(1,:)) && r(m,1)>=r(1,1) && r(m,2)<=0.8*r(1,2); %#ok<AGROW>
    nm = strrep(N{m},',',' ');
    fprintf(h,'%s,%s,%s,%s,%d\n',nm,csv(n(m,:)),csv(w(m,:)),csv(r(m,:)),ok(m)); fprintf('%-16s %4d %3d %3d %3d %3d | %6.2f %6.2f %6.2f %6.2f %6.2f | %5.2f %6.3f %5.2f  %s\n',nm,n(m,:),w(m,:),r(m,:),char('admissible'*ok(m)));
end
fclose(h); r(~ok,2) = inf; [~,k] = min(r(:,2)); if ~any(ok), fprintf('no candidate is admissible\n'); else, fprintf('chosen by the rule: %s\n',N{k}); end
end
function s = csv(x), s = sprintf('%.4g,',x); s = s(1:end-1); end
