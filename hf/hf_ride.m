function O = hf_ride()
%HF_RIDE  Lasting jerk against jolts: HF1, HF2, exponents, windows (docs/PROTOCOL_HF.md).
c = hfCandidates(); [X,g] = hfLoad('none'); [~,nm] = hfMetrics(1,c.Ts,c); out = fullfile(projectRoot(),'hf','results');
G = {'B, development',1;'US-101, C and C2',[2 3];'I-80',4:6;'C',2;'C2',3;'I1',4;'I2',5;'I3',6;'I-80 without cars with tracking faults',14:16}; cn = {'reactive','preview, accepted','preview, guard off'};
J = cell(numel(X),1); M = zeros(numel(X),12); T = zeros(numel(X),1); for i = 1:numel(X), j = hfJerk(double(X{i}.a),c.Ts); J{i} = j(c.warm:end); M(i,:) = hfMetrics(J{i},c.Ts,c); T(i) = numel(J{i})*c.Ts/60; end
f = fopen(fullfile(out,'ride_metrics.csv'),'w'); fprintf(f,'group,controller,runs,minutes'); fprintf(f,',%s',nm{:}); fprintf(f,',largest peak\n');
d = fopen(fullfile(out,'ride_differences.csv'),'w'); fprintf(d,'group,controller minus reactive,metric,difference,lower,upper\n'); hhSeed(1); O = struct();
ok = ~cellfun(@(r) any(r.fault),X(:)); gf = g; gf(:,1) = gf(:,1)+10; gf(~ok,1) = 0;                 % blocks 14-16: I-80, only cars tracked without fault
for a = 1:size(G,1)
    if G{a,2}(1)>10, [i1,i2,i3] = trio(gf,G{a,2}); else, [i1,i2,i3] = trio(g,G{a,2}); end
    I = {i1,i2,i3}; V = cell(1,3);
    for k = 1:3, V{k} = M(I{k},:); m = mean(V{k},1); m(10) = sum(V{k}(:,10).*T(I{k}))/sum(T(I{k})); fprintf(f,'"%s","%s",%d,%.1f',G{a,1},cn{k},numel(I{k}),sum(T(I{k}))); fprintf(f,',%.4f',m); fprintf(f,',%.2f\n',max(V{k}(:,9))); O.m(a,k,:) = m; end
    N = numel(i1); w = T(i1); b = randi(N,N,2000);
    for k = 2:3, for q = 1:12
        D = V{k}(:,q)-V{1}(:,q); if q==10, z = sum(D(b).*w(b))./sum(w(b)); e = sum(D.*w)/sum(w); else, z = mean(D(b)); e = mean(D); end
        z = sort(z); O.d(a,k,q,:) = [e z([50 1951])]; fprintf(d,'"%s","%s","%s",%.4f,%.4f,%.4f\n',G{a,1},cn{k},nm{q},e,z([50 1951]));
    end, end
end
fclose(f); fclose(d);
f = fopen(fullfile(out,'ride_sensitivity.csv'),'w'); fprintf(f,'group,quantity,setting,reactive,preview accepted,preview guard off\n');        % does the ranking depend on the candidates?
for a = 1:3, I = cell(1,3); [I{1},I{2},I{3}] = trio(g,G{a,2});
    for h = c.jJgrid, fprintf(f,'"%s",jolts per min,above %g m/s3',G{a,1},h); for k = 1:3, n = 0; for i = I{k}', n = n+size(hfEpisodes(abs(J{i})>h,c.Ts,c.sep,0),1); end, fprintf(f,',%.3f',n/sum(T(I{k}))); end, fprintf(f,'\n'); end
    for h = c.jSgrid, fprintf(f,'"%s",share of time,above %g m/s3',G{a,1},h); for k = 1:3, fprintf(f,',%.3f',mean(abs(cell2mat(J(I{k})))>h)); end, fprintf(f,'\n'); end
    for h = c.jSgrid(1:3), for br = c.bridgeGrid, for mi = c.minGrid, fprintf(f,'"%s",share in long episodes,jS %g bridge %g min %g',G{a,1},h,br,mi); q = c; q.jS = h; q.bridge = br; q.minLen = mi;
        for k = 1:3, s = 0; for i = I{k}', E = hfEpisodes(abs(J{i})>h,c.Ts,br,mi); s = s+sum(E(:,2)-E(:,1)+1); end, fprintf(f,',%.3f',s*c.Ts/60/sum(T(I{k}))); end, fprintf(f,'\n'); end, end, end
end
fclose(f); p = [1 1.5 2 3 4 5 6 8 10 12]; O.p = p; f = fopen(fullfile(out,'ride_exponents.csv'),'w'); fprintf(f,'group,controller,value'); fprintf(f,',%g',p); fprintf(f,'\n');
for a = 1:3, I = cell(1,3); [I{1},I{2},I{3}] = trio(g,G{a,2}); N = numel(I{1}); b = randi(N,N,1000); Z = zeros(N,numel(p),3); for k = 1:3, for i = 1:N, Z(i,:,k) = sum(bsxfun(@power,abs(J{I{k}(i)}),p),1); end, end
    for k = 2:3, for q = 1:numel(p), u = Z(:,q,k); v = Z(:,q,1); z = sort((sum(u(b))./sum(v(b))).^(1/p(q))); O.r(a,k,q,:) = [(sum(u)/sum(v))^(1/p(q)) z([25 976])]; end        % same cars, same samples
        t = {'ratio to reactive','lower','upper'}; for h = 1:3, fprintf(f,'"%s","%s","%s"',G{a,1},cn{k},t{h}); fprintf(f,',%.3f',O.r(a,k,:,h)); fprintf(f,'\n'); end, end, end
fclose(f); W = []; n = 200;                                                                       % same car, same 20 s, both controllers
for a = 2:3, [i1,i2] = trio(g,G{a,2}); for i = 1:numel(i1), for s = 1:n:numel(J{i1(i)})-n+1, x = hfMetrics(J{i1(i)}(s:s+n-1),c.Ts,c); y = hfMetrics(J{i2(i)}(s:s+n-1),c.Ts,c); W(end+1,:) = [a x y]; end, end, end %#ok<AGROW>
f = fopen(fullfile(out,'ride_windows.csv'),'w'); fprintf(f,'group,windows of 20 s,preview has lower rms,of these with more jolts,of these with higher peak,rank correlation rms-share,rms-longest,rms-p99,rms-peak,rms-jolts\n');
for a = 2:3, w = W(W(:,1)==a,2:end); lo = w(:,13)<w(:,1); q = [w(:,1:12);w(:,13:24)]; cr = @(k) rankCorr(q(:,1),q(:,k)); fprintf(f,'"%s",%d,%d,%d,%d,%.2f,%.2f,%.2f,%.2f,%.2f\n',G{a,1},size(w,1),sum(lo),sum(lo & w(:,22)>w(:,10)),sum(lo & w(:,21)>w(:,9)),cr(2),cr(3),cr(8),cr(9),cr(10)); end
fclose(f); O.G = G(:,1);
end
function [i1,i2,i3] = trio(g,b)
% Rows of the three controllers behind the same cars, in the same order.
i = cell(1,3); for k = 1:3, q = find(ismember(g(:,1),b) & g(:,2)==k); [~,s] = sortrows(g(q,[1 3])); i{k} = q(s); end
i1 = i{1}; i2 = i{2}; i3 = i{3}; assert(isequal(g(i1,[1 3]),g(i2,[1 3]),g(i3,[1 3])));
end
function r = rankCorr(x,y), a = rk(x); b = rk(y); a = a-mean(a); b = b-mean(b); r = sum(a.*b)/sqrt(sum(a.^2)*sum(b.^2)); end
function r = rk(x), [~,~,k] = unique(x); n = accumarray(k,1); e = cumsum(n); r = e(k)-(n(k)-1)/2; end
