function O = hf2_ride()
%HF2_RIDE  A and B in the stored closed loops: HA1, HA2, HA3, HB1, HB2 (docs/PROTOCOL_HF2.md).
c = hf2Candidates(); [R,g] = hf2Stored(c); out = fullfile(projectRoot(),'hf2','results'); cn = {'reactive','preview, accepted','preview, guard off'};
[~,nm] = hfMetrics(1,c.Ts,c); ok = ~[R.fault]; gr = {'B, development',1,[];'US-101, C and C2',[2 3],[];'I-80',4:6,[];'I-80 without cars with tracking faults',4:6,ok}; hhSeed(11);
D = zeros(numel(R),7);                              % per run: M, M*S, S, jolts, B, minutes, two jolts or more
for i = 1:numel(R), r = R(i); n = numel(r.M); D(i,:) = [sum(r.M) sum(r.M.*r.S) sum(r.S) n sum(r.B) r.T n>1]; end
H = reshape([R.H],12,[])';
f = fopen(fullfile(out,'ride.csv'),'w'); fprintf(f,'group,controller,runs,minutes,rms,p99,jolts,jolts per min,A: M per min,A: M*S per min,mean context S at a jolt,B per min,runs with two jolts or more\n');
u = fopen(fullfile(out,'ride_differences.csv'),'w'); fprintf(u,'group,controller minus reactive,quantity,difference,lower,upper\n');
w = fopen(fullfile(out,'ride_factor.csv'),'w'); fprintf(w,'group,controller,value'); fprintf(w,',g=%g',c.g); fprintf(w,',ranking turns at g\n');
qn = {'A: M per min','A: M*S per min','mean context S at a jolt','B per min'};
for a = 1:size(gr,1)
    if isempty(gr{a,3}), I = hf2Rows(g,gr{a,2}); else, I = hf2Rows(g,gr{a,2},gr{a,3}); end, N = size(I,1); b = randi(N,N,2000);
    for k = 1:3, d = D(I(:,k),:); s = sum(d,1); O.v(a,k,:) = [s(1)/s(6) s(2)/s(6) s(3)/max(s(4),1) s(5)/s(6)]; O.two(a,k) = s(7);
        fprintf(f,'"%s","%s",%d,%.1f,%.3f,%.3f,%d,%.3f,%.3f,%.3f,%.3f,%.3f,%d\n',gr{a,1},cn{k},N,s(6),mean(H(I(:,k),1)),mean(H(I(:,k),8)),s(4),s(4)/s(6),O.v(a,k,:),s(7)); end
    x = D(I(:,1),:); y0 = boot(x,b);
    for k = 2:3, y = boot(D(I(:,k),:),b);
        for q = 1:4, z = sort(y(:,q)-y0(:,q)); O.d(a,k,q,:) = [O.v(a,k,q)-O.v(a,1,q) z([50 1951])']; fprintf(u,'"%s","%s","%s",%.3f,%.3f,%.3f\n',gr{a,1},cn{k},qn{q},O.d(a,k,q,:)); end
        e = zeros(3,numel(c.g)); for q = 1:numel(c.g), h = [1 c.g(q)]; if isinf(c.g(q)), h = [0 1]; end, v = squeeze(O.v(a,[1 k],1:2))*h'; z = sort((y(:,1:2)*h')./(y0(:,1:2)*h')); e(:,q) = [v(2)/v(1);z(50);z(1951)]; end
        t = -(O.v(a,k,1)-O.v(a,1,1))/(O.v(a,k,2)-O.v(a,1,2)); if t<0, t = NaN; end, O.turn(a,k) = t; O.ratio(a,k,:,:) = e;
        t3 = {'ratio to reactive','lower','upper'}; for q = 1:3, fprintf(w,'"%s","%s","%s"',gr{a,1},cn{k},t3{q}); fprintf(w,',%.3f',e(q,:)); if q==1, fprintf(w,',%.2f\n',t); else, fprintf(w,',\n'); end, end
    end
end
fclose(f); fclose(u); fclose(w);
f = fopen(fullfile(out,'novelty.csv'),'w'); fprintf(f,'quantity,controller,runs'); fprintf(f,',%s',nm{:}); fprintf(f,',size M per min\n');      % does A or B only repeat an old measure?
for k = 1:2, t = ismember(g(:,1),2:6) & g(:,2)==k; i = find(t & D(:,4)>0); A = D(i,2)./D(i,6); q = zeros(1,13); for h = 1:12, q(h) = hf2RankCorr(A,H(i,h)); end, q(13) = hf2RankCorr(A,D(i,1)./D(i,6)); O.novA(k,:) = q; fprintf(f,'"A: M*S per min","%s",%d',cn{k},numel(i)); fprintf(f,',%.2f',q); fprintf(f,'\n');
    i = find(t & D(:,4)>1); A = D(i,5)./D(i,6); q = zeros(1,13); for h = 1:12, q(h) = hf2RankCorr(A,H(i,h)); end, q(13) = hf2RankCorr(A,D(i,1)./D(i,6)); O.novB(k,:) = q; fprintf(f,'"B per min","%s",%d',cn{k},numel(i)); fprintf(f,',%.2f',q); fprintf(f,'\n'); end
fclose(f);
end
function v = boot(d,b)
% Resampled cars: M per min, M*S per min, mean S at a jolt, B per min.
s = zeros(size(b,2),6); for q = 1:6, x = d(:,q); s(:,q) = sum(x(b),1)'; end
v = [s(:,1)./s(:,6) s(:,2)./s(:,6) s(:,3)./max(s(:,4),1) s(:,5)./s(:,6)];
end
