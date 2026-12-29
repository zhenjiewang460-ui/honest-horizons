function T = final_loop(name,s,part,nPart)
%FINAL_LOOP  Closed-loop runs on a locked block; result is cached.
%   S = 1 clean sensing, S = 2 noise 0.3 m, V2X loss 30 %, latency 0.2 s.
%   PART of NPART lets several processes share the 60 vehicles; 0 of 0 only collects.
if nargin<3, part = 1; nPart = 1; end
cfg0 = hhConfig(); root = projectRoot(); f = @(p) fullfile(root,'cache',sprintf('final_loop_%s_%d_%d.mat',name,s,p));
F = {struct('sigma',0,'drop',0,'delay',0),struct('sigma',0.3,'drop',0.3,'delay',2)}; tag = {'clean sensing','noise 0.3 m, V2X loss 30 %, latency 0.2 s'};
if nPart>0 && ~exist(f(part),'file')
    Q = load(fullfile(root,'cache','final_s1.mat')); Q = exportPredictor(Q.P,cfg0);
    C = accConditions(); nVeh = 60;
    if ~strcmp(name,'C')                 % confirmation blocks: condition 6 is the repaired controller (H8)
        C = [C zeros(5,1); C(5,:) 1]; if name(1)=='I', nVeh = 30; end
    end
    T = exp7_closedloop(Q,name,cfg0,nVeh,F{s},tag{s},C,part,nPart); save(f(part),'T','-v7');
end
d = dir(fullfile(root,'cache',sprintf('final_loop_%s_%d_*.mat',name,s))); T = [];
for i = 1:numel(d), a = load(fullfile(root,'cache',d(i).name)); a = a.T; if isempty(T), T = a; else, T.M = [T.M;a.M]; T.veh = [T.veh;a.veh]; end, end
end
