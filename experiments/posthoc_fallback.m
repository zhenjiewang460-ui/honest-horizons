function T = posthoc_fallback(name,s,part,nPart)
%POSTHOC_FALLBACK  EXPLORATORY: written after the locked test had refuted H5.
%   In one of 60 test runs the preview controller came within 0.8 m of its leader.
%   Cause: during the first 4 s of a track no forecast exists. The controller then
%   used the reactive law with the soft preview gains, a combination that fails the
%   distance rule. Here the fallback uses the tuned reactive gains instead.
%   Rows: frozen controller, the same with fallback gains, GRU without bound + fallback.
%   POSTHOC_FALLBACK(NAME,0) collects finished parts in results/posthoc_NAME.csv.
%   This block has been looked at, so the result is a hypothesis, not a confirmation.
if nargin<3, part = 1; nPart = 1; end
cfg = hhConfig(); root = projectRoot(); if s==0, T = collect(name,root); return, end
Q = load(fullfile(root,'cache','final_s1.mat')); Q = exportPredictor(Q.P,cfg);
F = {struct('sigma',0,'drop',0,'delay',0),struct('sigma',0.3,'drop',0.3,'delay',2)}; tag = {'clean','degraded'};
C = accConditions(); C = [C(5,:) 0; C(5,:) 1; C(4,:) 1];
T = exp7_closedloop(Q,name,cfg,60,F{s},['EXPLORATORY, block ' name ', ' tag{s}],C,part,nPart);
save(fullfile(root,'cache',sprintf('posthoc_%s_%d_%d.mat',name,s,part)),'T','-v7');
end
function T = collect(name,root)
f = fopen(fullfile(root,'results',['posthoc_' name '.csv']),'w'); T = [];
fprintf(f,'EXPLORATORY - found after the locked test\nsensing,controller,min_time_gap_s,share_below_0p9s,rms_jerk,strongest_braking,mean_time_gap_s,rms_accel,mean_smallest_distance_m,worst_smallest_distance_m\n');
tag = {'clean','degraded'}; nm = {'GRU + bound, frozen','GRU + bound, fallback gains','GRU without bound, fallback gains'};
for s = 1:2
    d = dir(fullfile(root,'cache',sprintf('posthoc_%s_%d_*.mat',name,s))); M = [];
    for i = 1:numel(d), a = load(fullfile(root,'cache',d(i).name)); M = [M; a.T.M]; end %#ok<AGROW>
    if isempty(M), continue, end
    for m = 1:3
        v = [mean(M(:,:,m),1) min(M(:,7,m))]; fprintf(f,'%s,"%s",%s\n',tag{s},nm{m},strjoin(arrayfun(@(x) sprintf('%.3f',x),v,'UniformOutput',false),','));
        fprintf('%-9s %-34s runs %d  rms jerk %.3f  mean time gap %.2f  worst distance %.2f  runs below 1.5 m: %d\n',tag{s},nm{m},size(M,1),v(3),v(5),v(8),sum(M(:,7,m)<1.5));
    end
    T{s} = M; %#ok<AGROW>
end
fclose(f);
end
