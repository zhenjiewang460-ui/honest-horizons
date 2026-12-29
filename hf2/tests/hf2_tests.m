function ok = hf2_tests()
%HF2_TESTS  Executable checks of V2.5-HF2. Every line must end with PASS. Written with AI (Claude).
c = hf2Candidates(); ok = true; Ts = c.Ts; hhSeed(7);
% 1 one signal by hand: 20 s of 0.2, jolt (0.2 s of 3, 0.4 s of -1.5), 5 s of 0, the same jolt again
b = 0.2*repmat([1;-1],100,1); w = [3;3;-1.5;-1.5;-1.5;-1.5]; z = @(n) zeros(n,1); j = [b;w;z(50);w;z(20)];
V = hf2Events(j,c); [M,S,G,K,m] = hf2Startle(j,V,c); B = hf2Recurrence(V,c);
say(isequal(V(:,1:3),[201 201 206;257 257 262]) && near(V(:,4:8),[3 0.6 1 20 0;3 0.6 1 5 1]),'events by hand: borders, peak, duration, direction, pause');
g1 = 1-1/400; g2 = 1-1/sqrt(sqrt(400)); 
say(near(M,1.5*sqrt(0.6)*[1;1]) && near(G,[g1;g2]) && near(m,[0.2;0]) && near(K,[0.9;1]) && near(S,[0.9*g1;g2]),'A by hand: size, growth of calm, shaking, context');
say(near(B,[0;g2*exp(-5/60)]),'B by hand: 0 for the first jolt, then pause and memory');
% 2 what the author said about A must hold for the formula
T = [1 2 4 8 10 20 40]; a = zeros(size(T)); for i = 1:7, q = [w;z(10*T(i));w]; e = hf2Events(q,c); [~,s] = hf2Startle(q,e,c); a(i) = s(2); end
say(all(diff(a)>0) && a(3)-a(2)>a(6)-a(5) && near(a(5),0.95),'Q1-Q3: grows with calm, fast at first, 0.95 after 10 s');
h = [0 0.02 0.1 0.3 0.6 1.2]; a = zeros(size(h)); for i = 1:6, q = [h(i)*b;w]; e = hf2Events(q,c); [~,s] = hf2Startle(q,e,c); a(i) = s; end
say(all(diff(a)<0) && abs(a(2)-a(1))<0.02 && a(4)>0.8*a(1) && a(6)>0,'Q4: slight shaking reduces by its degree, a tiny one hardly, no reset');
f = @(p,n) size1([z(100);p*ones(n,1);z(50)],c); say(f(3.6,5)/f(3,5)>f(3,6)/f(3,5) && f(3,6)>f(3,5),'Q5: 20 % more peak counts more than 20 % more duration, both count');
% 3 the two mechanisms are separate
P = hf2Pairs(); R = zeros(12,3); for i = 1:12, R(i,:) = one(P(i),c); end; e = @(i,k,q) abs(R(i,q)-R(k,q))<1e-9; r = [R(9:12,2) R(9:12,3)];
say(e(1,2,3) && ~e(1,2,2) && e(3,4,2) && ~e(3,4,3) && e(7,8,2) && ~e(7,8,3),'pairs: P1 changes only A, P2 and P4 change only B');
say(~e(5,6,2) && ~e(5,6,3),'pair P3 changes both: from this comparison A and B cannot be told apart');
say(max(abs(r([1 2],1)-r([3 4],1)))<1e-3 && isequal(r(1:2,2),[0;0]) && near(r(3,2),r(4,2)) && r(1,1)>1.1*r(2,1) && r(3,2)>0.5,'2 x 2: calm moves only A, earlier jolts move only B');
same = true; zero = 0; for i = 1:12, x = P(i).j; p = P(i-mod(i-1,2)).j; if i>8, p = P(9).j; end, same = same && near(sort(abs(x)),sort(abs(p))) && numel(x)==1200; u = cumsum(x)*Ts; zero = max([zero abs(u(end)) abs(sum(u)*Ts)]); end
mm = zeros(8,12); for i = 1:8, mm(i,:) = hfMetrics(P(i).j,Ts,c); end; d = abs(mm(1:2:7,:)-mm(2:2:8,:)); say(same && zero<1e-9 && max(max(d(:,[1 2 5:12])))<1e-9,'partners: same samples, same rms, percentiles, peak and number of jolts; speed returns');
j2 = 1.5*P(6).j; e1 = hf2Events(P(6).j,c); e2 = hf2Events(j2,c); x1 = hf2Startle(P(6).j,e1,c); x2 = hf2Startle(j2,e2,c); say(near(x2,1.5*x1) && near(hf2Recurrence(e1,c),hf2Recurrence(e2,c)),'jolts 1.5 times as large: A follows, B does not');
% 4 nothing later changes the context of a jolt
q = P(4).j; e = hf2Events(q,c); [~,s1] = hf2Startle(q,e,c); b1 = hf2Recurrence(e,c); k = e(2,3)+round(c.sep/Ts)+2; q(k:end) = 1.9*randn(numel(q)-k+1,1); e2 = hf2Events(q,c); [~,s2] = hf2Startle(q,e2,c); b2 = hf2Recurrence(e2,c);
say(isequal(e(1:2,:),e2(1:2,:)) && isequal(s1(1:2),s2(1:2)) && isequal(b1(1:2),b2(1:2)),'changing everything later than 1 s after a jolt changes neither its context nor its recurrence');
c0 = c; c0.Tb = 0; c0.tau = Inf; c0.kind = 0; e = hf2Events(P(5).j,c); e(2,7) = 0; say(isequal(hf2Recurrence(e,c0),[0;1;2;3]),'B without pause, memory and kind is the number of earlier jolts');
say(isempty(hf2Startle(z(100),hf2Events(z(100),c),c)) && isempty(hf2Recurrence(zeros(0,8),c)),'a ride without a jolt gives empty results');
% 5 the accepted add-on is unchanged and its negative result is still there
f = fopen(fullfile(projectRoot(),'hf2','docs','hf_r2_check.csv')); q = textscan(f,'%s %f %f','Delimiter',',','HeaderLines',1); fclose(f); d = 0; for i = 1:numel(q{1}), d = d+~isequal(hf2Checksum(fullfile(projectRoot(),'hf',q{1}{i})),[q{2}(i) q{3}(i)]); end
say(d==0 && numel(q{1})>=20,sprintf('%d program and data files of V2.4-HF R2 unchanged',numel(q{1})));
[X,g] = hfLoad('none'); X = X(g(:,2)<3); g = g(g(:,2)<3,:); r1 = hf2Warn(X,g,1,5,1,4,1,c,[]); r2 = hf2Warn(X,g,2,5,1,4,1,c,[]);
say(max(abs([r1.recall r1.precision r2.recall r2.precision]-[31/133 0.204 10/141 0.097]))<6e-4,'HF3 repeated: the GRU warns as badly as accepted in V2.4-HF (recall 0.233 and 0.071)');
if ok, fprintf('HF2 TESTS PASSED\n'); else, fprintf('HF2 TESTS FAILED\n'); end
    function say(t,s), w_ = {'FAIL','PASS'}; fprintf('%-100s %s\n',s,w_{1+(t>0)}); ok = ok && t; end
end
function t = near(a,b), t = isequal(size(a),size(b)) && max(abs(a(:)-b(:)))<1e-12; end
function M = size1(j,c), M = hf2Startle(j,hf2Events(j,c),c); end
function r = one(p,c)
V = hf2Events(p.j,c); [M,S] = hf2Startle(p.j,V,c); B = hf2Recurrence(V,c); k = true(size(M)); if ~isnan(p.target), k = V(:,1)/10>p.target & V(:,1)/10<p.target+2; end
r = [sum(M(k)) sum(M(k).*S(k)) sum(B(k))];
end
