function hf2_make_need(name,part,nPart)
%HF2_MAKE_NEED  Look-ahead with a forecast that is better than the GRU on purpose.
%   The speed of the followed car expected by the GRU is mixed with its TRUE FUTURE: 25, 50 and 75 %
%   of the forecast error remain. A calculation of requirements, impossible in a car, never a warning
%   system. 0 % and 100 % must be the stored values of V2.4-HF (checked for every sample).
%   Block C is in the package, block B needs us101_B.mat of the V1 package in data/processed.
%   The frozen controllers and network are run, not changed. Writes hf2/data/need_*.mat.
if nargin<2, part = 1; nPart = 1; end
cfg = hhConfig(); root = projectRoot(); [f,~,cfg] = siteOf(name,cfg); S = loadBlock(f); yr = sgSmooth(S.y,S.seg,cfg.refWin); E = causalStates(S,cfg); L = sceneGraph(S,E,cfg);
n = 60; if name(1)=='B', n = 24; end, v = loopVehicles(S,name,cfg,n); v = v(part:nPart:end); C = v2Controllers('guard'); Ts = cfg.Ts; m = 50; w = m+45; mix = [0 0.25 0.5 0.75 1]; Y = {}; bad = 0;
Q = load(fullfile(root,'models','frozen','final_s1.mat')); P = exportPredictor(Q.P,cfg); [X,g] = hfLoad('none'); blocks = {'B','C','C2','I1','I2','I3'};
for i = 1:numel(v), sc = makeScenario(S,E,L,yr,v(i),cfg);
    for a = 1:2
        par = accParameters(C.par(a,:)); mode = C.par(a,1); R = simulateReference(sc,P,mode,par); k = (41:sc.n)'; d = [diff(sc.truth)/Ts;0]; d(end) = d(end-1);
        gru = hfPath(R.p(k,:),R.vT(k),w); fut = reshape(d(min(bsxfun(@plus,k,0:w),sc.n)),numel(k),[]); fut(:,1) = R.vT(k); q = zeros(sc.n,10,5,'uint8');
        for h = 1:5, V = fut+mix(h)*(gru-fut); if mix(h)==1, V = gru; end
            J = abs(hfRollout(R.s(k),R.v(k),R.a(k),R.cmd(k),R.y(k),sc.len(k,1),V,R.half(k,:),R.trust(k),mode,par,Ts,P.tauAct,m)); for b = 1:10, q(k,b,h) = uint8(round(20*max(J(:,(b-1)*5+(1:5)),[],2))); end, end
        o = X{g(:,1)==find(strcmp(blocks,name)) & g(:,2)==a & g(:,3)==v(i)}; bad = max([bad;abs(double(reshape(q(:,:,[1 5])-o.q(:,:,[6 3]),[],1)))]);
        Y{end+1} = struct('block',name,'veh',v(i),'ctrl',a,'n',sc.n,'q',q(:,3:10,2:4)); %#ok<AGROW>
    end
end
assert(bad<=1,'the end points differ from the stored look-ahead'); save(fullfile(root,'hf2','data',sprintf('need_%s_%dof%d.mat',name,part,nPart)),'Y','-v7'); fprintf('%s part %d of %d: %d runs, end points differ by at most %g steps of 0.05 m/s3\n',name,part,nPart,numel(Y),bad);
end
