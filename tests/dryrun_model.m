% DRYRUN_MODEL  Build the model graph with stand-in functions and execute it.
% GNU Octave only. This checks wiring and signal sizes; it is NOT a Simulink simulation.
assert(exist('OCTAVE_VERSION','builtin')>0,'The dry run replaces Simulink functions. In MATLAB use run_simulink.');
root = projectRoot(); addpath(fullfile(root,'tests','mock_simulink'));
cfg = hhConfig(); T = load(fullfile(root,'models','hh_predictor.mat')); P = T.P;
S = loadBlock(fullfile(root,'data','sample','us101_sample.mat')); E = causalStates(S,cfg); L = sceneGraph(S,E,cfg);
yr = sgSmooth(S.y,S.seg,cfg.refWin); C = accConditions(); C = C([2 3 4 5],:);
build_hh_model(tempdir); g = mockGraph();
% Every size must follow from the diagram. In V2 37 ports were open and R2026b did not compile.
[a,b] = traceSizes(g.ws.P,g.ws.scn,g.ws.acc); assert(isempty(a),'size of %s is open',strjoin(a',', '));
for i = 1:numel(g.blk), if isfield(g.blk{i}.p,'declared'), g.blk{i}.p = rmfield(g.blk{i}.p,'declared'); end, end, g1 = mockGraph(); mockGraph(g);
[a2,~] = traceSizes(g.ws.P,g.ws.scn,g.ws.acc); assert(isempty(a2),'size of %s is open without declared ports',strjoin(a2',', '));
k = cellfun(@(q) ~isempty(strfind(q.path,'/dim_')),g.blk); for i = find(k), g.blk{i}.p.Dimensions = '-1'; end %#ok<STREMP>
mockGraph(g); a3 = traceSizes(g.ws.P,g.ws.scn,g.ws.acc); assert(any(~cellfun(@isempty,strfind(a3,'predictor, input "z"'))),'the size check is blind'); mockGraph(g1); g = g1;
fprintf('sizes: %d ports known, 0 open; without both safeguards %d open, z among them (the fault of V2)\n',size(b,1),numel(a3)); nf = sum(cellfun(@(b) strcmp(b.type,'MATLAB Function'),g.blk));
fprintf('blocks %d, lines %d, MATLAB Function blocks %d\n',numel(g.blk),numel(g.lines),nf);
n = accumarray(S.veh,1); [~,o] = sort(n,'descend'); worst = 0;
F = {struct('sigma',0,'drop',0,'delay',0),struct('sigma',0.3,'drop',0.3,'delay',2)};
for f = 1:2, for m = 1:4
    sc = cutScenario(makeScenario(S,E,L,yr,o(3+f),cfg,F{f}),110); par = accParameters([C(m,:) 1 guardLevel()]);
    R = simulateReference(sc,P,C(m,1),par); [scn,acc] = scenarioSignals(sc,C(m,1),par,P.T);
    [d,txt] = compareLoop(interpretModel(P,scn,acc),R,1e-9); worst = max([worst d]);
    fprintf('fault case %d mode %d: state %.1e forecast %.1e interval %.1e command %.1e speed %.1e gap %.1e  %s\n',f,C(m,1),d,txt);
end, end
% the variables saved inside the model must be sufficient to run it on their own
w = g.ws; w.acc.tStop = 8; interpretModel(w.P,w.scn,w.acc); fprintf('model workspace is self-contained\n');
P2 = P; P2.tauAct = 1.025*P.tauAct; [d,txt] = compareLoop(interpretModel(P2,scn,acc),R,1e-6); assert(max(d)>1e-4);
fprintf('negative control (actuator lag 0.41 s): %.1e, %s\n',max(d),txt);
assert(worst<1e-9); fprintf('dry run PASSED (wiring equals reference; not a Simulink result)\n');
