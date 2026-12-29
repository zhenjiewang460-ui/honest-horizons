function d = goldenLoop()
%GOLDENLOOP  Closed loop against numbers that were stored with the V1 code in Octave.
%   24 runs: 2 recorded cars, clean and 0.2 s latency, 5 controllers of the study and the
%   repaired one. No random numbers are involved. Answers two questions: did V2 change the
%   published behaviour, and does MATLAB compute the same as Octave.
root = projectRoot(); cfg = hhConfig(); G = dlmread(fullfile(root,'tests','golden_loop.csv'),',',1,0); %#ok<DLMRD>
T = load(fullfile(root,'models','hh_predictor.mat')); S = loadBlock(fullfile(root,'data','sample','us101_sample.mat'));
E = causalStates(S,cfg); L = sceneGraph(S,E,cfg); yr = sgSmooth(S.y,S.seg,cfg.refWin); C = accConditions(); C = [C zeros(5,1); C(5,:) 1]; U = unique(G(:,1:3),'rows'); d = 0;
for i = 1:size(U,1)
    g = G(all(bsxfun(@eq,G(:,1:3),U(i,:)),2),4:9); c = C(U(i,3),:);
    R = simulateReference(makeScenario(S,E,L,yr,U(i,1),cfg,struct('sigma',0,'drop',0,'delay',U(i,2))),T.P,c(1),accParameters(c)); k = g(:,1);
    d = max(d,max(max(abs([R.gap(k) R.v(k) R.cmd(k) R.p(k,25) R.half(k,25)]-g(:,2:6)))));
end
fprintf('closed loop, %d runs: largest difference to the stored reference %.1e\n',size(U,1),d);
assert(size(U,1)==24 && d<1e-6,'closed loop differs from the stored reference');
end
