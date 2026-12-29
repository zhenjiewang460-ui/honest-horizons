function rep = run_simulink(nScenarios,outDir)
%RUN_SIMULINK  Acceptance test in real Simulink, in four stages.
%   1 build    create hh_closed_loop.slx from build_hh_model.m
%   2 compile  update the diagram: sizes, types, C code of the MATLAB Function blocks
%   3 compare  recorded scenarios x 2 sensing cases x 4 controllers; every logged signal
%              against the reference loop, sample by sample (tolerance 1e-6)
%   4 control  the same comparison with a wrong actuator lag must FAIL. If it does not,
%              the comparison is blind and stage 3 proves nothing.
%   Writes simulink_acceptance.csv, one complete log and two pictures to OUTDIR
%   (default: results). Gains as in the study, controller 3 with the guard of V2.
%   STATUS: never executed by the assistant; needs MATLAB and Simulink.
if nargin<1, nScenarios = 3; end
assert(~exist('OCTAVE_VERSION','builtin'),'This test needs MATLAB and Simulink.');
root = projectRoot(); if nargin<2, outDir = fullfile(root,'results'); end
cfg = hhConfig(); tol = 1e-6; rep.stage = 'build';
T = load(fullfile(root,'models','hh_predictor.mat')); P = T.P;
S = loadBlock(fullfile(root,'data','sample','us101_sample.mat'));
E = causalStates(S,cfg); L = sceneGraph(S,E,cfg); yr = sgSmooth(S.y,S.seg,cfg.refWin);
mdl = build_hh_model(); fprintf('stage 1 build    ok: %s\n',which([mdl '.slx']));
set_param(mdl,'SimulationCommand','update'); fprintf('stage 2 compile  ok\n');
n = accumarray(S.veh,1); [~,o] = sort(n,'descend'); C = accConditions(); C = C([2 3 4 5],:); rep.d = [];
flt = {struct('sigma',0,'drop',0,'delay',0),struct('sigma',0.3,'drop',0.3,'delay',2)};
fid = fopen(fullfile(outDir,'simulink_acceptance.csv'),'w'); closer = onCleanup(@() fclose(fid)); %#ok<NASGU>
fprintf(fid,'MATLAB %s,%s\nvehicle,fault_case,mode,dev_state,dev_forecast,dev_interval,dev_command,dev_speed,dev_gap,note\n',version,datestr(now,31)); %#ok<TNOW1,DATST>
for q = 1:nScenarios
    for f = 1:2
        for m = 1:4
            sc = makeScenario(S,E,L,yr,o(q),cfg,flt{f}); par = accParameters([C(m,:) 1 guardLevel()]);
            R = simulateReference(sc,P,C(m,1),par); out = runModel(mdl,P,sc,C(m,1),par);
            [d,txt] = compareLoop(out,R,tol); rep.d(end+1,:) = d;
            fprintf(fid,'%d,%d,%d,%.3e,%.3e,%.3e,%.3e,%.3e,%.3e,%s\n',o(q),f,C(m,1),d,txt);
            if max(d)>=tol, fprintf('vehicle %d, fault case %d, mode %d: %s\n',o(q),f,C(m,1),txt); end
        end
    end
end
rep.max = max(rep.d(:)); rep.passed = rep.max<tol;
fprintf('stage 3 compare  %d runs, largest deviation %.1e\n',size(rep.d,1),rep.max);
P2 = P; P2.tauAct = 1.025*P.tauAct; out2 = runModel(mdl,P2,sc,C(m,1),par);   % 0.41 s instead of 0.40 s
dc = compareLoop(out2,R,tol); rep.control = max(dc); rep.sensitive = rep.control>100*tol;
fprintf(fid,'%d,2,%d,%.3e,%.3e,%.3e,%.3e,%.3e,%.3e,negative control: must deviate\n',o(q),C(m,1),dc);
fprintf('stage 4 control  deviation %.1e with a wrong actuator lag (must be large)\n',rep.control);
save(fullfile(outDir,'simulink_log.mat'),'out','R','sc','par');
if rep.passed && rep.sensitive, fprintf('SIMULINK ACCEPTANCE PASSED\n'); else, fprintf('SIMULINK ACCEPTANCE FAILED, see simulink_acceptance.csv\n'); end
try                                                   % pictures are evidence, not a criterion
    print(['-s' mdl],'-dpng','-r150',fullfile(outDir,'simulink_model.png'));
    t = (0:numel(R.gap)-1)'*P.T; h = figure('Color','w');
    subplot(2,1,1); plot(t,reshape(out.log_gap,[],1),t,R.gap,'--'); ylabel('gap [m]'); legend('Simulink','reference loop'); grid on
    title(sprintf('hh\\_closed\\_loop, MATLAB %s',version('-release')));
    subplot(2,1,2); plot(t,reshape(out.log_cmd,[],1),t,R.cmd,'--'); ylabel('command [m/s^2]'); xlabel('time [s]'); grid on
    print(h,fullfile(outDir,'simulink_vs_reference.png'),'-dpng','-r150');
catch e, fprintf('pictures not written: %s\n',e.message);
end
open_system(mdl);
end

function out = runModel(mdl,P,sc,mode,par)
% The variables live in the model workspace, which hides the base workspace.
[scn,acc] = scenarioSignals(sc,mode,par,P.T); in = Simulink.SimulationInput(mdl);
in = in.setVariable('P',P,'Workspace',mdl); in = in.setVariable('scn',scn,'Workspace',mdl); in = in.setVariable('acc',acc,'Workspace',mdl);
in = in.setModelParameter('StopTime',sprintf('%.17g',acc.tStop)); out = sim(in);
end
