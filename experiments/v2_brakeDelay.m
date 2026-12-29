function v2_brakeDelay()
%V2_BRAKEDELAY  Block B, injected braking of 4 m/s^2: when does each controller react?
cfg=hhConfig(); S=loadBlock(siteOf('B',cfg)); E=causalStates(S,cfg); L=sceneGraph(S,E,cfg); yr=sgSmooth(S.y,S.seg,cfg.refWin); v=loopVehicles(S,'B',cfg,24); T=load(fullfile(projectRoot(),'models','hh_predictor.mat')); P=T.P; C=v2Controllers('events'); G=v2Controllers('guard'); D=[]; K=[];
for i=1:numel(v), sc=makeScenario(S,E,L,yr,v(i),cfg); k=151; if sc.n<k+20 || (sc.truth(k)-sc.truth(k-5))/0.5<3, continue, end, sc=cutScenario(injectEvent(sc,'brake',4,15,0.1),k+150); 
 for m=1:3, q={C.par(1,:),C.par(2,:),G.par(2,:)}; q=q{m}; R=simulateReference(sc,P,q(1),accParameters(q)); j=find(R.cmd(k:end)<-2,1); if isempty(j), j=NaN; end, t(m)=(j-1)/10; if m==2, z=k+16; K=[K;R.p(z,15) sc.truth(min(z+30,sc.n))-sc.truth(z)]; end, end, D=[D;t]; end %#ok<AGROW>
fprintf('time until the command is below -2 m/s2, median: reactive %.2f  V1 %.2f  V2 %.2f s, n %d; median delay V1 %.2f, V2 %.2f\n',median(D(all(isfinite(D),2),:)),sum(all(isfinite(D),2)),median(D(all(isfinite(D),2),2)-D(all(isfinite(D),2),1)),median(D(all(isfinite(D),2),3)-D(all(isfinite(D),2),1)));
fprintf('1.6 s after the start of braking: forecast for the next 3 s median %.1f m, recorded+event %.1f m\n',median(K));
end
