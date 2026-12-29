function rep = tum_acceptance(level)
%TUM_ACCEPTANCE  One command for the complete acceptance test.
%   TUM_ACCEPTANCE          every check that needs no long training
%   TUM_ACCEPTANCE('full')  adds the training of the toolbox LSTM (needs blocks A and B)
%   Writes acceptance/<date>_<release>/ with summary.csv, report.md, log.txt and, from
%   Simulink, two pictures and a CSV. Each check ends as
%     PASS      executed here, result within tolerance
%     FAIL      executed here, error or outside tolerance; the report names a first step
%     NOT RUN   not executed, with the reason. NOT RUN never counts as passed.
%   In GNU Octave the Simulink and toolbox checks are always NOT RUN.
if nargin<1, level = 'normal'; end
root = fileparts(mfilename('fullpath')); old = cd(root); back = onCleanup(@() cd(old)); %#ok<NASGU>
startup_hh; oct = exist('OCTAVE_VERSION','builtin')>0; if oct, rel = ['Octave_' version]; else, rel = ['MATLAB_R' version('-release')]; end
out = fullfile(root,'acceptance',[datestr(now,'yyyymmdd_HHMMSS') '_' rel]); mkdir(out); %#ok<TNOW1,DATST>
lg = fullfile(out,'log.txt'); diary(lg); full = strcmp(level,'full'); dat = @(b) exist(fullfile(root,'data','processed',['us101_' b '.mat']),'file')>0;
sl = ~oct && license('test','Simulink') && exist('new_system','builtin')+exist('new_system','file')>0; dl = ~oct && exist('gruLayer','file')>0;
noM = 'needs MATLAB'; noS = 'needs MATLAB with Simulink'; noD = 'needs MATLAB with Deep Learning Toolbox';
T = {'T0','Environment','release and products listed',true,'',@() environment(oct,root)
'T1','Syntax check of all files','0 errors',~oct,noM,@() syntaxCheck(root)
'T2','Unit tests','12 lines PASS',true,'',@unitTests
'T3','Edge cases and future scrambling','"edge cases PASSED"',true,'',@() runScript('edge_cases',out,oct)
'T4','Closed loop against stored V1 numbers','24 runs, below 1e-6',true,'',@goldenLoop
'T5','One-minute demo','three "ok", 5 s errors within 0.05 m',true,'',@() runScript('run_demo',out,oct)
'T6','Locked test repeated from frozen weights','GRU 3.373 m at 5 s, all within 0.01 m',dat('C'),'needs data/processed/us101_C.mat',@frozenBenchmark
'T7','Simulink model: build, compile, 24 runs, negative control','deviation below 1e-6, control must deviate',sl,noS,@() simulinkTest(out)
'T8','Network against gruLayer','one convention below 1e-4',dl,noD,@() checkToolboxTwin()
'T9','LSTM trained with the toolbox','5 s error on block B below 4.5 m',dl && full && dat('A') && dat('B'),'only with tum_acceptance(''full''), Deep Learning Toolbox and blocks A, B from the V1 package',@lstmTest};
n = size(T,1); S = cell(n,3); fprintf('Honest Horizons acceptance, %s, %s\n',strrep(rel,'_',' '),datestr(now,31)); %#ok<TNOW1,DATST>
for i = 1:n
    fprintf('\n---- %s %s\n',T{i,1:2}); t = tic; S(i,:) = {'NOT RUN',0,T{i,5}};
    if T{i,4}
        try, T{i,6}(); S(i,:) = {'PASS',toc(t),''};
        catch e
            m = strrep(strrep(e.message,root,'<project>'),char(10),' '); w = ''; q = 1; if numel(e.stack)>1 && strcmp(e.stack(1).name,'assert'), q = 2; end
            if ~isempty(e.stack), w = sprintf(' (%s:%d)',e.stack(q).name,e.stack(q).line); end %#ok<CHARTEN>
            S(i,:) = {'FAIL',toc(t),[m w]}; fprintf('error: %s%s\nfirst step: %s\n',m,w,acceptanceHint(m));
            for k = 1:numel(e.stack), fprintf('   at %s line %d\n',e.stack(k).name,e.stack(k).line); end
            if isfield(e,'cause') || isprop_(e,'cause'), for k = 1:numel(e.cause), fprintf('   cause: %s\n',e.cause{k}.message); end, end
        end
    end
    fprintf('%s %s %s\n',T{i,1},S{i,1},S{i,3});
end
nP = sum(strcmp(S(:,1),'PASS')); nF = sum(strcmp(S(:,1),'FAIL')); nN = n-nP-nF; need = strcmp(S(1:9,1),'PASS');
if nF>0, v = 'FAILED'; elseif all(need), v = 'ACCEPTED'; else, v = 'INCOMPLETE'; end
fprintf('\n%s: %d passed, %d failed, %d not run. Results: acceptance/%s\n',v,nP,nF,nN,strrep(out,[fileparts(out) filesep],'')); diary off; hidePaths(lg,root);
f = fopen(fullfile(out,'summary.csv'),'w'); fprintf(f,'id,check,expected,status,seconds,note\n'); for i = 1:n, fprintf(f,'%s,"%s","%s",%s,%.0f,"%s"\n',T{i,1:2},strrep(T{i,3},'"',''''),S{i,1:2},strrep(S{i,3},'"','''')); end, fclose(f);
f = fopen(fullfile(out,'report.md'),'w'); fprintf(f,'# Acceptance run: %s\n\n%s, %s. %d passed, %d failed, %d not run.\n\n| ID | Check | Expected | Status | s | Note |\n|---|---|---|---|---|---|\n',v,strrep(rel,'_',' '),datestr(now,31),nP,nF,nN); %#ok<TNOW1,DATST>
for i = 1:n, fprintf(f,'| %s | %s | %s | **%s** | %.0f | %s |\n',T{i,1:3},S{i,1:2},strrep(S{i,3},'|','/')); if strcmp(S{i,1},'FAIL'), fprintf(f,'| | first step | %s | | | |\n',strrep(acceptanceHint(S{i,3}),'|','/')); end, end, fclose(f);
rep.verdict = v; rep.id = T(:,1); rep.status = S(:,1); rep.folder = out;
end

function environment(oct,root)
% Product names and versions only. VER would also print the licence number.
v = ver; for i = 1:numel(v), fprintf('%s %s\n',v(i).Name,v(i).Version); end, fprintf('%s\n',computer);
f = {'models/hh_predictor.mat','models/hh_pipeline.mat','data/sample/us101_sample.mat','data/loop_vehicles.csv','tests/golden_loop.csv'};
for i = 1:numel(f), assert(exist(fullfile(root,f{i}),'file')>0,'%s is missing, unpack the ZIP completely',f{i}); end
if ~oct
    c = mex.getCompilerConfigurations('C','Selected'); if isempty(c), fprintf('C compiler: none selected, T7 may fail\n'); else, fprintf('C compiler: %s\n',c(1).Name); end
end
end
function syntaxCheck(root)
d = {'.','src','src/plot','experiments','simulink','toolbox','tests','tools','video'}; n = 0; bad = 0;
for i = 1:numel(d), f = dir(fullfile(root,d{i},'*.m')); for k = 1:numel(f)
    m = checkcode(fullfile(root,d{i},f(k).name),'-m0','-id'); n = n+1; t = {}; if ~isempty(m), t = {m.id}; end
    e = ismember(t,{'SYNER','NOPAR','NOPAR2','MCERR'}); for q = 1:numel(m), e(q) = e(q) || ~isempty(regexpi(m(q).message,'parse error|syntax','once')); end
    bad = bad+any(e); if any(e), fprintf('%s/%s: %s\n',d{i},f(k).name,m(find(e,1)).message); end
end, end
fprintf('%d files, %d with syntax errors\n',n,bad); assert(bad==0,'syntax errors, see log');
end
function unitTests(), assert(run_tests(),'at least one unit test failed'); end
function runScript(name,out,oct)
if oct, HH_NOPLOT = true; end %#ok<NASGU>
close all; txt = evalc(name); fprintf('%s',txt); assert(isempty(strfind(txt,'DIFF')),'demo differs from the expected values'); %#ok<STREMP>
if ~oct, h = findobj('Type','figure'); for i = 1:numel(h), print(h(i),fullfile(out,sprintf('%s_%d.png',name,i)),'-dpng','-r120'); end, end
end
function simulinkTest(out)
r = run_simulink(3,out); assert(r.passed,'Simulink deviates from the reference by %.1e',r.max); assert(r.sensitive,'negative control did not deviate, the comparison is blind');
end
function lstmTest(), r = trainLstmToolbox(); assert(r.rmse(5)<4.5,'LSTM error at 5 s is %.2f m',r.rmse(5)); end
function t = isprop_(e,p), t = ~exist('OCTAVE_VERSION','builtin') && isprop(e,p); end
function hidePaths(f,root)
% The log may go into a public repository: remove the user name from paths.
h = fopen(f); if h<0, return, end, s = fread(h,inf,'*char')'; fclose(h); s = strrep(s,root,'<project>'); u = getenv('USERPROFILE'); if isempty(u), u = getenv('HOME'); end
if ~isempty(u), s = strrep(s,u,'<home>'); end, h = fopen(f,'w'); fwrite(h,s); fclose(h);
end
