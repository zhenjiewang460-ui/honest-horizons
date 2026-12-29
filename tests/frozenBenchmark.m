function r = frozenBenchmark()
%FROZENBENCHMARK  Repeat the locked test on block C from data and stored weights.
%   Builds the windows again and applies the frozen models. No training, no cache.
root = projectRoot(); cfg = hhConfig(); file = fullfile(root,'data','processed','us101_C.mat');
W = blockWindows(file,cfg,blockLimits('C')); M = {'cv',0,1;'idm',4,1;'ridge',4,1;'gru',4,3}; r = zeros(4,2);
h = fopen(fullfile(root,'results','final_C_benchmark.csv')); X = textscan(h,['%s' repmat('%f',1,14)],'Delimiter',',','HeaderLines',1); fclose(h);
for i = 1:4
    e = 0; for s = 1:M{i,3}, T = load(fullfile(root,'models','frozen',sprintf('m1_%s_K%d_s%d.mat',M{i,1},M{i,2},s))); D = applyModel(T.M,W,cfg)-W.Y; e = e+mean(D(:,25).^2)/M{i,3}; end
    r(i,:) = [sqrt(e) X{7}(strcmp(X{1},M{i,1}) & X{2}==M{i,2})]; fprintf('%-6s RMSE at 5 s %.3f m, published %.3f m\n',M{i,1},r(i,:));
end
fprintf('%d windows of %d vehicles, never used for training\n',numel(W.veh),numel(unique(W.veh)));
assert(max(abs(r(:,1)-r(:,2)))<0.01,'benchmark differs from the published table');
end
