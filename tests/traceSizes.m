function [open_,known] = traceSizes(P,scn,acc) %#ok<INUSD>
%TRACESIZES  Which signal sizes follow from the diagram, and which would Simulink have to guess?
%   GNU Octave only, works on the graph recorded by build_hh_model (mock_simulink). Sizes are
%   passed forward and backward with cautious rules until nothing changes:
%     - Constant, clock, From Workspace and Signal Specification know their size
%     - a delay or integrator with a non-scalar initial value knows its size. A SCALAR initial
%       value may be expanded and proves nothing
%     - a sum or product needs all inputs, because a scalar input may be expanded
%     - a MATLAB Function block needs all inputs before its code can be analysed, unless the
%       size of a port is declared
%   OPEN_ lists the ports that stay unknown. Simulink then falls back to a default size (a
%   scalar), which is how V2 failed in R2026b: "z" of the predictor became 1 x 1.
%   This is a model of the propagation, not Simulink.
g = mockGraph(); B = g.blk; n = numel(B); path = cellfun(@(b) b.path,B,'UniformOutput',false); type = cellfun(@(b) b.type,B,'UniformOutput',false);
L = zeros(numel(g.lines),4);                          % source block, port, target block, port
for i = 1:numel(g.lines), q = g.lines{i}; L(i,:) = [find(strcmp(path,q{1})) q{2} find(strcmp(path,q{3})) q{4}]; end
no = zeros(n,1);                                      % port number of In1 and Out1 blocks
for i = find(ismember(type,{'In1','Out1'})), s = find(strcmp(type,type{i}) & strcmp(cellfun(@fileparts,path,'UniformOutput',false),fileparts(path{i}))); no(i) = find(s==i); end
E = zeros(0,4);                                       % the same connections without subsystem borders
for i = 1:size(L,1)
    if any(strcmp(type{L(i,3)},{'Subsystem','Out1','Scope'})), continue, end
    a = L(i,1:2);
    while any(strcmp(type{a(1)},{'In1','Subsystem'}))
        if strcmp(type{a(1)},'In1'), p = find(strcmp(path,fileparts(path{a(1)}))); k = L(:,3)==p & L(:,4)==no(a(1));
        else, o = find(strcmp(type,'Out1') & no'==a(2) & strcmp(cellfun(@fileparts,path,'UniformOutput',false),path{a(1)})); k = L(:,3)==o; end
        a = L(k,1:2);
    end
    E(end+1,:) = [a L(i,3:4)]; %#ok<AGROW>
end
In = cell(n,20); Ou = cell(n,8); T = portSizes(); chg = true;
while chg
    chg = false;
    for i = 1:size(E,1)
        a = Ou{E(i,1),E(i,2)}; b = In{E(i,3),E(i,4)};
        if isempty(b) && ~isempty(a), In{E(i,3),E(i,4)} = a; chg = true; elseif isempty(a) && ~isempty(b), Ou{E(i,1),E(i,2)} = b; chg = true; end
    end
    for i = 1:n
        b = B{i}; x = In(i,:); y = Ou(i,:); m = sum(E(:,3)==i); all_ = m>0 && all(~cellfun(@isempty,x(1:m)));
        switch b.type
            case 'From Workspace', y{1} = [size(eval(b.p.VariableName),2)-1 1];
            case 'Constant', y{1} = size(eval(b.p.Value));
            case 'Digital Clock', y{1} = [1 1];
            case 'Reshape', if all_, y{1} = [1 prod(x{1})]; end
            case 'Signal Specification', w = str2num(b.p.Dimensions); if isequal(w,-1), [x{1},y{1}] = same(x{1},y{1}); else, if isscalar(w), w = [w 1]; end, x{1} = w; y{1} = w; end %#ok<ST2NM>
            case {'Gain','Delay'}, [x{1},y{1}] = same(x{1},y{1});
            case {'Unit Delay','Discrete-Time Integrator'}
                w = size(eval(b.p.InitialCondition)); if prod(w)>1, x{1} = w; end, [x{1},y{1}] = same(x{1},y{1});
            case {'Sum','Product'}, if all_, w = x{1}; for q = 2:m, if prod(x{q})>1, w = x{q}; end, end, y{1} = w; end
            case 'MATLAB Function'
                k = find(strcmp({T.block},b.path(find(b.path=='/',1)+1:end))); t = T(k);
                if isfield(b,'p') && isfield(b.p,'declared')
                    for q = 1:size(t.in,1), if any(strcmp(b.p.declared,t.in{q,1})), x{q} = t.in{q,2}; end, end
                    for q = 1:size(t.out,1), if any(strcmp(b.p.declared,t.out{q,1})), y{q} = t.out{q,2}; end, end
                end
                if all_, for q = 1:size(t.out,1), if isempty(y{q}), y{q} = t.out{q,2}; end, end, end
        end
        if ~isequal(x,In(i,:)) || ~isequal(y,Ou(i,:)), In(i,:) = x; Ou(i,:) = y; chg = true; end
    end
end
open_ = {}; known = {};
for i = 1:n
    m = sum(E(:,3)==i); mo = max([0; E(E(:,1)==i,2)]); nm = path{i}(find(path{i}=='/',1)+1:end); t = [];
    if strcmp(B{i}.type,'MATLAB Function'), t = T(strcmp({T.block},nm)); end
    for q = 1:m
        l = sprintf('%s, input %d',nm,q); if ~isempty(t), l = sprintf('%s, input "%s"',nm,t.in{q,1}); end
        if isempty(In{i,q}), open_{end+1,1} = l; else, known(end+1,:) = {l,In{i,q}}; end %#ok<AGROW>
        if ~isempty(t) && ~isempty(In{i,q}), assert(isequal(In{i,q},t.in{q,2}),'%s: %s arrives, %s expected',l,mat2str(In{i,q}),mat2str(t.in{q,2})); end
    end
    for q = 1:mo
        l = sprintf('%s, output %d',nm,q); if ~isempty(t), l = sprintf('%s, output "%s"',nm,t.out{q,1}); end
        if isempty(Ou{i,q}), open_{end+1,1} = l; else, known(end+1,:) = {l,Ou{i,q}}; end %#ok<AGROW>
    end
end
end
function [a,b] = same(a,b), if isempty(a), a = b; elseif isempty(b), b = a; end, end
