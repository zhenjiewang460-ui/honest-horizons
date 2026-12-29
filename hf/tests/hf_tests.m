function ok = hf_tests(quick)
%HF_TESTS  Executable checks of the add-on. Every line must end with PASS.
%   Needs only the files of the package. HF_TESTS('quick') leaves out the 24 stored runs.
c = hfCandidates(); T = c.Ts; if nargin<1, quick = ''; end, ok = true; C = accConditions(); hhSeed(5); [S0,E0,L0,y0,cf,P] = sample(); car = first(S0);
% 1 vector controller = frozen controller
d = 0; hit = zeros(1,3);
for q = 1:4000
    md = floor(rand*4); p = accParameters(); if md==0, p = accParameters(C(2,:)); end, if rand<0.3, p(16) = -99; end
    g = rand*60; if rand<0.3, g = g/10; end, vT = rand*25; vE = max(vT+3*randn,0); a = randn; f = cumsum(rand(1,25)*6); h = rand(1,25)*10; t = double(rand<0.7); aT = 3*randn;
    x = hhStepController(g,vT,vE,a,f,h,100,t,md,p,T,aT); d = max(d,abs(x-hfControl(g,vT,vE,a,f,h,t,md,p,T,aT))); hit = hit+[abs(x-a)>0.501 md==3 && t<0.5 md==3 && p(16)>-99 && aT<-1];
end
say(d<1e-12 && all(hit>50),sprintf('vector controller equals the frozen one, 4000 cases, largest difference %.1e',d));
% 2 look ahead equals the later simulation if its assumption is true
sc = steady(); par = accParameters(C(2,:)); R = simulateReference(sc,P,0,par); k = 50; vT = R.vT(k); V = vT*ones(1,96);
J = hfRollout(R.s(k),R.v(k),R.a(k),R.cmd(k),R.y(k),sc.len(k,1),V,R.half(k,:),R.trust(k),0,par,T,P.tauAct,50); j = hfJerk(R.a,T); d = max(abs(J'-j(k+(1:50)))); W = hfRollout(R.s(k),R.v(k),R.a(k),R.cmd(k),R.y(k),sc.len(k,1),0.9*V,R.half(k,:),1,0,par,T,P.tauAct,50); d2 = max(abs(W'-j(k+(1:50))));
say(d<1e-2 && max(abs(j(k+(1:50))))>0.05 && d2>10*d,sprintf('look ahead equals the later jerk behind a car of constant speed, difference %.1e (wrong speed: %.1e)',d,d2));
% 3 no warning uses the future
[a,b,k0] = scrambled(); m = c.warm:k0; e = 0; for f = 1:5, e = max(e,max(max(abs(double(a(m,:,f))-double(b(m,:,f)))))); end, y = max(max(abs(double(a(m,:,6))-double(b(m,:,6)))));
say(e==0 && y>0,'scores up to t0 do not change when everything after t0 is changed; the yardstick does');
% 4 episodes and descriptors by hand
x = zeros(100,1); x([11:20 25:30 61:62]) = 1; say(isequal(hfEpisodes(x,T,0.4,0),[11 30;61 62]) && isequal(hfEpisodes(x,T,0.3,0),[11 20;25 30;61 62]) && isequal(hfEpisodes(x,T,0.4,1),[11 30]) && isempty(hfEpisodes(0*x,T,1,0)),'episode borders on a hand-made signal');
x = zeros(600,1); x(101:200) = 0.5; x(401:402) = -3; m = hfMetrics(x,T,c); w = [sqrt((100*0.25+2*9)/600) 102/600 10 10/60 (50+6)*0.1 (100*0.2+2*2.7)*0.1 0.5 0.5 3 1]; say(max(abs(m(1:10)-w))<1e-12,'ten descriptors against values worked out by hand');
% 5 synthetic pairs
S = hfTwins(); m = zeros(6,12); z = 0; for i = 1:6, m(i,:) = hfMetrics(S(i).j,T,c); u = cumsum(S(i).j)*T; z = max(z,max(abs([u(end) sum(u)*T]))); end
say(all(cellfun(@numel,{S.j})==600) && z<1e-9 && abs(m(1,1)-m(2,1))<1e-12 && isequal(sort(S(3).j),sort(S(4).j)) && isequal(sort(S(5).j),sort(S(6).j)),'pairs: 60 s, speed and acceleration return to zero, equal rms or equal samples');
% 6 warnings by hand: jolts at 100 and 300, warnings at 75 (2.5 s before), 200 (false), 295 (too late)
c.tol = 0; [n,l] = hfJudge([75 200 295],[100;300],1,4,c,500); s = zeros(550,1); s([75 90 200 295]) = 1; w = hfIssue(s,zeros(550,1),0.5,4,c,500); q = zeros(550,1); q(75) = 3; w2 = hfIssue(s,q,0.5,4,c,500);
say(isequal(n(1:5),[2 1 3 1 1]) && abs(l-2.5)<1e-9 && isequal(w,[75 200 295]) && w2(1)==90,'issue and judgement of warnings on a hand-made run'); c = hfCandidates();
% 7 with the later measurements and forecasts the look ahead gives exactly the later jerk, both controllers
sc = cutScenario(makeScenario(S0,E0,L0,y0,car,cf),400); G = v2Controllers('guard'); d = [0 0];
for q = 1:2, par = accParameters(G.par(q,:)); md = G.par(q,1); R = simulateReference(sc,P,md,par); j = hfJerk(R.a,T); k = (41:10:sc.n-51)'; s = R.s(k); v = R.v(k); a = R.a(k); u = R.cmd(k);
    for h = 1:50, s = s+T*v; v0 = v; v = max(v0+T*a,0); a = a+T/P.tauAct*(u-a); i = k+h; u = hfControl(R.y(i)-sc.len(i,1)-s,R.vT(i),v,u,R.p(i,:),R.half(i,:),R.trust(i),md,par,T,R.X(i,3)); d(q) = max(d(q),max(abs((u-a)/P.tauAct-j(i)))); end, end
say(all(d<1e-9),sprintf('look ahead with later measurements equals the later jerk, both controllers: %.1e %.1e',d));
% 8 a perfect score must find the jolts, otherwise the judgement itself would be at fault
[X,g] = hfLoad('none'); n = zeros(1,6); for i = find(g(:,1)==1 & g(:,2)<3)', j = hfJerk(double(X{i}.a),T); l = X{i}.n-50; s = 0*j; for k = c.warm:l, s(k) = max(abs(j(k+11:k+40))); end
    q = abs(j); q(1:c.warm-1) = 0; e = hfEpisodes(q>c.jJ,T,c.sep,0); n = n+hfJudge(hfIssue(s,j,c.jJ,c.H,c,l),e(:,1),c.Lmin,c.H,c,l); end
say(n(2)/n(1)>0.9 && n(4)/n(3)>0.9,sprintf('perfect knowledge finds %d of %d jolts, %d of %d warnings right (block B)',n([2 1 4 3])));
% 9 the frozen project still gives its stored numbers
if strcmp(quick,'quick'), disp('24 stored runs left out'); else, d = goldenLoop(); say(d<1e-6,'24 stored closed-loop runs of the accepted version unchanged'); end
if ok, fprintf('HF TESTS PASSED\n'); else, fprintf('HF TESTS FAILED\n'); end
    function say(t,s), w_ = {'FAIL','PASS'}; fprintf('%-110s %s\n',s,w_{1+(t>0)}); ok = ok && t; end
    function sc = steady()
        % A followed car at constant speed, seen without noise. The ego car starts 10 m too close.
        sc = makeScenario(S0,E0,L0,y0,car,cf); n_ = 300; sc = cutScenario(sc,min(n_,sc.n)); t_ = (0:sc.n-1)'*T;
        sc.truth = 100+12*t_; sc.raw(:,1) = sc.truth; sc.meas(:,1) = sc.truth; sc.meas(:,6) = sc.meas(1,6); sc.id(:,1) = 1; sc.v0 = 12; sc.s0 = sc.truth(1)-sc.len(1,1)-10; sc.len(:,1) = sc.len(1,1);
    end
    function [a,b,k0] = scrambled()
        sc = cutScenario(makeScenario(S0,E0,L0,y0,car,cf),400); k0 = 200; s2 = sc; i_ = k0+1:sc.n; s2.truth(i_) = s2.truth(i_)-0.05*(i_-k0)'.^1.5; s2.meas(i_,1:5) = s2.meas(i_,1:5)+3*randn(numel(i_),5); s2.meas(i_,1) = s2.truth(i_);
        p_ = accParameters(); a = hfLookAhead(simulateReference(sc,P,3,p_),sc,3,p_,P,T,50); b = hfLookAhead(simulateReference(s2,P,3,p_),s2,3,p_,P,T,50);
    end
end
function [S0,E0,L0,y0,cf,P] = sample()
r = projectRoot(); cf = hhConfig(); S0 = loadBlock(fullfile(r,'data','sample','us101_sample.mat')); E0 = causalStates(S0,cf); L0 = sceneGraph(S0,E0,cf); y0 = sgSmooth(S0.y,S0.seg,cf.refWin);
q = load(fullfile(r,'models','hh_predictor.mat')); P = q.P;
end
function v = first(~), G = dlmread(fullfile(projectRoot(),'tests','golden_loop.csv'),',',1,0); v = G(1,1); end %#ok<DLMRD>
