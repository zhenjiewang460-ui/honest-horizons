function v2_dataFaults()
%V2_DATAFAULTS  Protocol V2, S7: are extreme errors forecast failures or data faults?
%   A window or a followed car counts as faulty if TRACKINGFAULT marks a sample in it. The
%   rule looks at the recorded track only, never at a forecast.
cfg = hhConfig(); root = projectRoot(); T = load(fullfile(root,'cache','m1_gru_K4_s1.mat')); f = fopen(fullfile(root,'results','v2_data_faults.csv'),'w');
fprintf(f,'block,windows,faulty_windows,rmse5,rmse5_without_faulty,errors_above_20m,of_these_faulty,loop_cars,loop_cars_faulty\n');
for b = {'C','C2','I1','I2','I3'}
    [file,~,s] = siteOf(b{1},cfg); W = loadWindows(b{1},cfg); S = loadBlock(file); D = applyModel(T.M,W,s)-W.Y; d = D(:,25);
    j = trackingFault(S); c = [0;cumsum(j)]; y = S.y;
    bad = c(min(W.row+50,numel(y))+1)-c(max(W.row-30,1))>0; big = abs(d)>20;
    v = loopVehicles(S,b{1},cfg,60-30*(b{1}(1)=='I')); vf = ismember(v,unique(S.veh(j)));
    x = [numel(d) sum(bad) sqrt(mean(d.^2)) sqrt(mean(d(~bad).^2)) sum(big) sum(big&bad) numel(v) sum(vf)];
    fprintf(f,'%s,%d,%d,%.3f,%.3f,%d,%d,%d,%d\n',b{1},x);
    fprintf('%-3s %6d windows, %4d with a tracking fault (%.2f %%) | RMSE at 5 s %.3f, without them %.3f m | errors above 20 m: %3d, of these faulty %3d | followed cars %d, faulty %d: %s\n',b{1},x(1:2),100*x(2)/x(1),x(3:8),sprintf('%d ',v(vf)));
end
fclose(f);
end
