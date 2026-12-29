function ok = precheck_simulink(outDir)
%PRECHECK_SIMULINK  Build, compile and measure the model before the acceptance test (about 1 min).
%   1 build    the same call as in run_simulink
%   2 compile  the same call as in run_simulink
%   3 sizes    every port of the six MATLAB Function blocks in the COMPILED model against
%              PORTSIZES: rows, columns, type double
%   This does not replace T7. No signal is compared here and nothing is simulated.
%   All nested causes of an error go to precheck.txt in OUTDIR (default: acceptance/precheck_<date>).
assert(~exist('OCTAVE_VERSION','builtin'),'This check needs MATLAB and Simulink.');
root = projectRoot(); if nargin<1, outDir = fullfile(root,'acceptance',['precheck_' datestr(now,'yyyymmdd_HHMMSS')]); end %#ok<TNOW1,DATST>
if ~exist(outDir,'dir'), mkdir(outDir); end
f = fullfile(outDir,'precheck.txt'); diary(f); stop = onCleanup(@() diary('off')); %#ok<NASGU>
ok = false; st = 'build'; mdl = 'hh_closed_loop'; fprintf('precheck, MATLAB %s, %s\n',version,datestr(now,31)); %#ok<TNOW1,DATST>
try
    mdl = build_hh_model(); fprintf('1 build    ok\n'); st = 'compile';
    set_param(mdl,'SimulationCommand','update'); fprintf('2 compile  ok\n'); st = 'sizes';
    [n,bad] = compiledSizes(mdl); ok = bad==0; fprintf('3 sizes    %d ports, %d wrong\n',n,bad);
catch e
    fprintf('STOPPED in step "%s"\n',st); showCauses(e,0);
end
if ok, fprintf('PRECHECK PASSED. Next: tum_acceptance (T7 is still open until it has run)\n');
else, fprintf('PRECHECK FAILED. Send %s\n',strrep(f,root,'<project>')); end
end

function [n,bad] = compiledSizes(mdl)
T = portSizes(); n = 0; bad = 0;
feval(mdl,[],[],[],'compile'); c = onCleanup(@() feval(mdl,[],[],[],'term')); %#ok<NASGU>
for i = 1:numel(T)
    h = get_param([mdl '/' T(i).block],'PortHandles'); q = {h.Inport,T(i).in,'in ';h.Outport,T(i).out,'out'};
    for s = 1:2
        w = q{s,2}; assert(numel(q{s,1})==size(w,1),'%s has %d ports, %d expected',T(i).block,numel(q{s,1}),size(w,1));
        for k = 1:size(w,1)
            d = get_param(q{s,1}(k),'CompiledPortDimensions'); y = get_param(q{s,1}(k),'CompiledPortDataType'); d = d(2:end); n = n+1;
            good = strcmp(y,'double') && (isequal(d(:)',w{k,2}) || (prod(w{k,2})==1 && prod(d)==1)); bad = bad+~good; m = ''; if ~good, m = sprintf('   <-- expected %s double',mat2str(w{k,2})); end
            fprintf('   %-30s %s %-7s %-9s %s%s\n',T(i).block,q{s,3},w{k,1},mat2str(d(:)'),y,m);
        end
    end
end
end

function showCauses(e,k)
fprintf('%s%s\n%s  id: %s\n',blanks(3*k),regexprep(e.message,'<[^>]*>',''),blanks(3*k),e.identifier);
if k==0 && ~isempty(e.stack), fprintf('  at %s line %d\n',e.stack(1).name,e.stack(1).line); end
for i = 1:numel(e.cause), showCauses(e.cause{i},k+1); end
end
