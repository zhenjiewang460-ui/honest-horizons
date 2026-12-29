function out = interpretModel(P,scn,acc) %#ok<INUSD>
%INTERPRETMODEL  Execute the recorded block graph (NOT a Simulink simulation).
g = mockGraph(); B = g.blk; n = numel(B); path = cellfun(@(b) b.path,B,'UniformOutput',false);
idx = @(p) find(strcmp(path,p));
% ---- resolve hierarchy: every block input -> source block and port -----------
L = g.lines; src = cell(n,1);
for i = 1:numel(L), d = idx(L{i}{3}); src{d}(L{i}{4},:) = [idx(L{i}{1}) L{i}{2}]; end
portNo = zeros(n,1);                       % creation order = port number
for i = 1:n
    if any(strcmp(B{i}.type,{'In1','Out1'}))
        par = fileparts(path{i});
        same = find(cellfun(@(b) strcmp(fileparts(b.path),par)&&strcmp(b.type,B{i}.type),B));
        portNo(i) = find(same==i);
    end
end
    function s = resolve(s)
        while true
            t = B{s(1)}.type;
            if strcmp(t,'In1'), par = idx(fileparts(path{s(1)})); assert(size(src{par},1)>=portNo(s(1)),'open input %s',path{s(1)}); s = src{par}(portNo(s(1)),:);
            elseif strcmp(t,'Subsystem')
                o = find(cellfun(@(b) strcmp(b.type,'Out1')&&strcmp(fileparts(b.path),path{s(1)}),B)); o = o(portNo(o)==s(2)); s = src{o}(1,:);
            else, return, end
        end
    end
act = find(~ismember(cellfun(@(b) b.type,B,'UniformOutput',false),{'In1','Out1','Subsystem','Scope'}));
nIn = containers.Map({'Signal Specification','From Workspace','Constant','Digital Clock','Reshape','Gain','Unit Delay','Delay','Discrete-Time Integrator','To Workspace','Product'},[1 0 0 0 1 1 1 1 1 1 2]);
S = cell(n,1); val = cell(n,1); code = cell(n,1);
for a = act(:)'
    b = B{a};
    switch b.type
        case 'Sum', k = numel(b.p.Inputs); case 'Mux', k = str2double(b.p.Inputs);
        case 'MATLAB Function'
            t = strsplit(b.p.Code,sprintf('\n')); h = regexp(t{1},'function\s+(.*?)=\s*\w+\((.*?)\)','tokens'){1};
            code{a}.in = strtrim(strsplit(h{2},',')); code{a}.out = strtrim(strsplit(strrep(strrep(h{1},'[',''),']',''),','));
            TT = portSizes(); q = TT(strcmp({TT.block},b.path(find(b.path=='/',1)+1:end))); assert(isequal(q.in(:,1)',code{a}.in) && isequal(q.out(:,1)',code{a}.out),'%s: port names differ from portSizes.m',b.path); code{a}.sz = {q.in(:,2)',q.out(:,2)'};
            body = t(2:end); while isempty(strtrim(body{end})), body(end) = []; end
            assert(strcmp(strtrim(body{end}),'end')); code{a}.body = strjoin(body(1:end-1),sprintf('\n')); k = numel(code{a}.in);
        otherwise, k = nIn(b.type);
    end
    assert(size(src{a},1)==k && (k==0 || all(src{a}(:,1)>0)),'%s: %d of %d inputs connected',b.path,size(src{a},1),k);
    for q = 1:k, S{a}(q,:) = resolve(src{a}(q,:)); end
end
T = P.T; N = round(acc.tStop/T)+1; st = cell(n,1); out = struct(); isSt = false(n,1);
for a = act(:)'
    if any(strcmp(B{a}.type,{'Unit Delay','Discrete-Time Integrator'})), st{a} = eval(B{a}.p.InitialCondition); isSt(a) = true; end
    if strcmp(B{a}.type,'Delay'), st{a} = {}; end
end
order = [];
for k = 1:N
    t = (k-1)*T; val = cell(n,1); done = false(n,1); todo = act(:)'; first = isempty(order);
    if ~first, todo = order; end
    while ~isempty(todo)
        rest = [];
        for a = todo
            if ~isSt(a) && ~isempty(S{a}) && ~all(done(S{a}(:,1))), rest(end+1) = a; continue, end %#ok<AGROW>
            b = B{a}; u = {}; if ~isSt(a), for q = 1:size(S{a},1), u{q} = val{S{a}(q,1)}{S{a}(q,2)}; end, end
            switch b.type
                case 'From Workspace', M = eval(b.p.VariableName); r = find(M(:,1)<=t,1,'last'); y = {M(r,2:end)'};
                case 'Constant', y = {eval(b.p.Value)};
                case 'Digital Clock', y = {t};
                case 'Signal Specification', w = str2num(b.p.Dimensions); if isscalar(w), w = [1 1]; end %#ok<ST2NM>
                    assert(isequal(size(u{1}),w) && isa(u{1},'double'),'%s: size or type differs from the specification',b.path); y = u;
                case 'Reshape', y = {u{1}(:)'};
                case 'Sum', y = {0}; for q = 1:numel(u), if b.p.Inputs(q)=='+', y{1} = y{1}+u{q}; else, y{1} = y{1}-u{q}; end, end
                case 'Product', y = {u{1}.*u{2}};
                case 'Gain', y = {eval(b.p.Gain)*u{1}};
                case 'Mux', y = {cat(1,u{:})};
                case {'Unit Delay','Discrete-Time Integrator'}, y = st(a);
                case 'Delay', d = eval(b.p.DelayLength); st{a}{end+1} = u{1}; if numel(st{a})>d, y = {st{a}{end-d}}; else, y = {0*u{1}}; end
                case 'To Workspace', w = u{1}; if k==1, out.(b.p.VariableName) = zeros([size(w) N]); end, out.(b.p.VariableName)(:,:,k) = w; y = {};
                case 'MATLAB Function', y = runBody(code{a},u);
                    assert(isequal(cellfun(@size,u,'UniformOutput',false),code{a}.sz{1}) && isequal(cellfun(@size,y,'UniformOutput',false),code{a}.sz{2}) && all(cellfun(@(q) isa(q,'double'),[u y])),'%s: a size or type differs from portSizes.m',b.path);
            end
            val{a} = y; done(a) = true; if first, order(end+1) = a; end %#ok<AGROW>
        end
        assert(numel(rest)<numel(todo),'algebraic loop or open input near %s',path{todo(1)}); todo = rest;
    end
    for a = act(isSt(act))(:)'
        u = val{S{a}(1,1)}{S{a}(1,2)};
        if strcmp(B{a}.type,'Unit Delay')
            assert(isequal(size(u),size(st{a})),'size mismatch at %s',path{a}); st{a} = u;
        else, st{a} = min(max(st{a}+T*u,eval(B{a}.p.LowerSaturationLimit)),eval(B{a}.p.UpperSaturationLimit)); end
    end
end
end
function y = runBody(c__,u__)
for i__ = 1:numel(u__), eval([c__.in{i__} ' = u__{i__};']); end
eval(c__.body);
y = cell(1,numel(c__.out)); for i__ = 1:numel(y), y{i__} = eval(c__.out{i__}); end
end
