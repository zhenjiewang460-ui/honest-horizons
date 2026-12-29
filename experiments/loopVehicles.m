function ok = loopVehicles(S,name,cfg,nVeh)
%LOOPVEHICLES  Random sample of cars that can serve as leader of the ego car.
%   Passenger cars seen for at least 30 s, without lane change or track gap.
%   MATLAB and Octave draw different random numbers. The vehicles that were used for
%   the published tables are therefore listed in data/loop_vehicles.csv and read from
%   there; blocks that are not listed are sampled as before.
f = fullfile(projectRoot(),'data','loop_vehicles.csv'); code = find(strcmp(name,{'C','C2','I1','I2','I3'}));
if exist(f,'file') && ~isempty(code)
    M = dlmread(f,',',1,0); ok = M(M(:,1)==code,3); %#ok<DLMRD>
    if numel(ok)>=nVeh, ok = ok(1:nVeh); return, end
end
[~,~,cfg] = siteOf(name,cfg); lim = blockLimits(name); [v,~,g] = unique(S.veh); n = accumarray(g,1);
c = accumarray(g,S.cls)./n; la = accumarray(g,S.lane,[],@(x) max(x)-min(x)); lm = accumarray(g,S.lane,[],@max);
f = accumarray(g,S.t,[],@min); e = accumarray(g,S.t,[],@max); s1 = accumarray(g,S.seg,[],@(x) max(x)-min(x));
ok = v(n>=300 & c==2 & la==0 & lm<=cfg.nThrough & f>=lim(1) & e<=lim(2) & s1==0);
hhSeed(cfg.seed+9); ok = ok(randperm(numel(ok))); ok = ok(1:min(nVeh,numel(ok)));
end
