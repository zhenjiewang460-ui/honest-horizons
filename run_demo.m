%RUN_DEMO  One-minute demonstration on the 130 s excerpt in data/sample.
%   No training, no toolbox, no download. Forecasts every vehicle with the shipped
%   model, prints errors next to the expected values and opens three figures.
%   The excerpt comes from the development block, so these numbers illustrate the
%   program; the results of the study are those of the locked block (README).
startup_hh; cfg = hhConfig(); root = projectRoot();
S = loadBlock(fullfile(root,'data','sample','us101_sample.mat'));
E = causalStates(S,cfg); L = sceneGraph(S,E,cfg);              % filters look back only
y.y = sgSmooth(S.y,S.seg,cfg.refWin); y.x = sgSmooth(S.x,S.seg,cfg.refWin);
W = makeWindows(S,E,L,y,cfg,[min(S.t)+cfg.warmSec max(S.t)-1]);
T = load(fullfile(root,'models','hh_pipeline.mat')); P = T.P;
[er,Z,g,Y] = pipelineErrors(P,W,cfg); s = scalePredict(P.U,Z,g); half = bsxfun(@times,s,P.q);
R = [scoreRmse(predictCV(W,cfg),W.Y,cfg); scoreRmse(applyModel(setfield(P.M,'K',1),W,cfg),W.Y,cfg); scoreRmse(Y,W.Y,cfg)]; %#ok<SFLD>
nm = {'constant speed','GRU, 1 leader','GRU, 4 leaders'}; cover = 100*mean(abs(er(:,[5 15 25]))<=half(:,[5 15 25]),1);
f = fullfile(root,'results','demo_expected.csv'); X = [];
if exist(f,'file'), X = dlmread(f,',',1,1); end %#ok<DLMRD>
fprintf('\n%d forecasts for %d vehicles. RMSE [m] at 1 2 3 4 5 s and mean over the horizon\n',numel(W.veh),numel(unique(W.veh)));
for i = 1:3
    fprintf('%-16s %s',nm{i},sprintf('%6.2f',R(i,:)));
    if ~isempty(X), fprintf('   expected 5 s: %.2f  %s',X(i,5),char(' ok '*(abs(X(i,5)-R(i,5))<0.05)+'DIFF'*(abs(X(i,5)-R(i,5))>=0.05))); end
    fprintf('\n');
end
fprintf('90 %% intervals cover %.1f / %.1f / %.1f %% of the outcomes at 1 / 3 / 5 s\n',cover);
if isempty(X)
    h = fopen(f,'w'); fprintf(h,'model,rmse1,rmse2,rmse3,rmse4,rmse5,rmse_mean\n'); for i = 1:3, fprintf(h,'%s%s\n',strrep(nm{i},',',' with'),sprintf(',%.4f',R(i,:))); end, fclose(h);
end
% ---- figures: one forecast in traffic, error by horizon, one closed loop
k = find(abs(W.Y(:,25)-5*W.v0)>15 & W.y0>150 & W.y0<350); e = sqrt(mean(er(k,:).^2,2)); [~,q] = min(abs(e-median(e))); i = k(q);
if ~exist('HH_NOPLOT','var')
    figSpaceTime(S,W,Y,half,i,W.lane(i),W.t0(i)+[-12 14],'');
    rm = @(p) sqrt(mean((p-W.Y).^2,1)); figure; plot(cfg.h,rm(predictCV(W,cfg)),cfg.h,rm(Y),'LineWidth',2); legend('constant speed','GRU, 4 leaders','Location','northwest'); xlabel('horizon [s]'); ylabel('RMSE [m]'); grid on; title('Error by forecast horizon (sample)');
end
T = load(fullfile(root,'models','hh_predictor.mat')); Q = T.P; [~,o] = max(accumarray(S.veh,1)); C = accConditions();
sc = makeScenario(S,E,L,y.y,o,cfg,struct('sigma',0,'drop',0,'delay',0)); tt = (1:sc.n)'*cfg.Ts; a = zeros(sc.n,2); gp = a; c2 = [2 5];
for i = 1:2, z = simulateReference(sc,Q,C(c2(i),1),accParameters([C(c2(i),:) 1])); a(:,i) = z.a; gp(:,i) = z.gap; end
fprintf('Following vehicle %d: rms jerk %.2f m/s^3 (tuned reactive ACC) and %.2f m/s^3 (forecast preview)\n',o,sqrt(mean((diff(a(41:end,:))/cfg.Ts).^2,1)));
if ~exist('HH_NOPLOT','var')
    figure; subplot(2,1,1); plot(tt,a,'LineWidth',1.6); ylabel('acceleration [m/s^2]'); grid on; legend('reactive ACC, tuned','preview, GRU + bound'); title('Closed loop behind a recorded vehicle');
    subplot(2,1,2); plot(tt,gp,'LineWidth',1.6); ylabel('gap [m]'); xlabel('time [s]'); grid on;
end
