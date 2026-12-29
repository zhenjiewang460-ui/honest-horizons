function add_block(src,dst,varargin)
ok = {'simulink/Sources/From Workspace','simulink/Math Operations/Reshape','simulink/Math Operations/Sum', ...
 'simulink/Math Operations/Product','simulink/Discrete/Delay','simulink/User-Defined Functions/MATLAB Function', ...
 'simulink/Discrete/Unit Delay','simulink/Sources/Constant','simulink/Sources/Digital Clock','simulink/Math Operations/Gain', ...
 'simulink/Discrete/Discrete-Time Integrator','simulink/Sinks/To Workspace','simulink/Signal Routing/Mux','simulink/Sinks/Scope', ...
 'simulink/Signal Attributes/Signal Specification','simulink/Ports & Subsystems/Subsystem','simulink/Sources/In1','simulink/Sinks/Out1'};
assert(any(strcmp(src,ok)),'unknown library block %s',src);
g = mockGraph();
for i = 1:numel(g.blk), assert(~strcmp(g.blk{i}.path,dst),'duplicate block %s',dst); end
[par,~] = fileparts(dst);
assert(strcmp(par,g.mdl) || any(cellfun(@(b) strcmp(b.path,par)&&strcmp(b.type,'Subsystem'),g.blk)),'no parent %s',par);
[~,t] = fileparts(src); b.path = dst; b.type = t; b.p = struct(); b.uid = numel(g.blk)+1;
for i = 1:2:numel(varargin), b.p.(varargin{i}) = varargin{i+1}; end
g.blk{end+1} = b;
if strcmp(t,'Subsystem')                       % library default content
    g.blk{end+1} = struct('path',[dst '/In1'],'type','In1','p',struct(),'uid',numel(g.blk)+1);
    g.blk{end+1} = struct('path',[dst '/Out1'],'type','Out1','p',struct(),'uid',numel(g.blk)+1);
    g.lines{end+1} = {[dst '/In1'],1,[dst '/Out1'],1};
end
mockGraph(g);
end
