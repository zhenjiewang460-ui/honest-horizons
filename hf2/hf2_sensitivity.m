function O = hf2_sensitivity()
%HF2_SENSITIVITY  Every combination of candidate values, not only the main one.
%   A: 1080 combinations (T10, curve, jc, beta, first jolt, jolt limit). B: 144 (Tb, tau, kind, limit).
%   Value: preview (accepted) divided by reactive, per minute, on US-101 and I-80.
c0 = hf2Candidates(); [X,g] = hfLoad('none'); k = find(g(:,1)>1 & g(:,2)<3); X = X(k); g = g(k,:); n = numel(X); J = cell(n,1); T = zeros(n,1);
for i = 1:n, J{i} = hfJerk(double(X{i}.a),c0.Ts); T(i) = (X{i}.n-c0.warm+1)*c0.Ts/60; end
road = 1+(g(:,1)>3); rn = {'US-101','I-80'}; mt = zeros(2,2); for r = 1:2, for a = 1:2, mt(r,a) = sum(T(road==r & g(:,2)==a)); end, end
out = fullfile(projectRoot(),'hf2','results'); f = fopen(fullfile(out,'multiverse_A.csv'),'w'); u = fopen(fullfile(out,'multiverse_B.csv'),'w');
fprintf(f,'road,jolt limit,T10,curve,jc,beta,ride before the start,ratio g=0,ratio g=1,ratio g=infinity,ranking turns at g\n'); fprintf(u,'road,jolt limit,Tb,tau,same kind,ratio,runs with two jolts reactive,runs with two jolts preview\n'); QA = []; QB = [];
for jJ = c0.jJgrid(2:4), c = c0; c.jJ = jJ; V = cell(n,1); W = []; m = [];
    for i = 1:n, V{i} = hf2Events(J{i},c,c.warm); e = V{i}; q = zeros(size(e,1),5); for t = 1:5, c.T10 = c0.T10grid(t); [~,~,~,~,q(:,t)] = hf2Startle(J{i},e,c); end, m = [m;q]; W = [W;i*ones(size(e,1),1) e]; end %#ok<AGROW>
    cell_ = road(W(:,1))+2*(g(W(:,1),2)-1); add = @(x) reshape(accumarray(cell_,x,[4 1]),2,2)./mt;      % road x controller, per minute
    for t = 1:5, for q = 1:3, for a = 1:3, for b = 1:4, for h = 0:1
        tt = W(:,8); if h, tt(W(:,9)==0) = 1e6; end, S = c0.curves{q}(tt/c0.T10grid(t)).*max(0,1-m(:,t)/c0.jcGrid(a)); M = W(:,5)/jJ.*W(:,6).^c0.betaGrid(b); s0 = add(M); s1 = add(M.*S); nm = {'counted from the start','calm'};
        for r = 1:2, y = -(s0(r,2)-s0(r,1))/(s1(r,2)-s1(r,1)); if y<0, y = NaN; end, v = [s0(r,2)/s0(r,1) sum([s0(r,2) s1(r,2)])/sum([s0(r,1) s1(r,1)]) s1(r,2)/s1(r,1) y]; QA(end+1,:) = [r jJ v c0.T10grid(t)==c0.T10]; %#ok<AGROW>
            fprintf(f,'%s,%g,%g,%s,%g,%g,%s,%.3f,%.3f,%.3f,%.2f\n',rn{r},jJ,c0.T10grid(t),c0.curveNames{q},c0.jcGrid(a),c0.betaGrid(b),nm{h+1},v); end
    end, end, end, end, end
    two = cellfun(@(e) size(e,1)>1,V); w2 = zeros(2,2); for r = 1:2, for a = 1:2, w2(r,a) = sum(two(road==r & g(:,2)==a)); end, end
    for a = 1:4, for b = 1:4, for h = 0:2, c.Tb = c0.TbGrid(a); c.tau = c0.tauGrid(b); c.kind = h; s = zeros(2,2);
        for i = find(two)', s(road(i),g(i,2)) = s(road(i),g(i,2))+sum(hf2Recurrence(V{i},c)); end, s = s./mt;
        for r = 1:2, QB(end+1,:) = [r jJ s(r,2)/s(r,1) h min(w2(r,:))]; fprintf(u,'%s,%g,%g,%g,%s,%.3f,%d,%d\n',rn{r},jJ,c.Tb,c.tau,c0.kindNames{h+1},s(r,2)/s(r,1),w2(r,:)); end %#ok<AGROW>
    end, end, end
end
fclose(f); fclose(u); O.A = QA; O.B = QB;
f = fopen(fullfile(out,'multiverse_summary.csv'),'w'); fprintf(f,'mechanism,road,jolt limit,setting,combinations,share with more for the preview,smallest ratio,largest ratio,share where the unknown g turns the ranking\n');
for r = 1:2, for jJ = c0.jJgrid(2:4), q = QA(QA(:,1)==r & QA(:,2)==jJ,:); fprintf(f,'A at g=1,%s,%g,all,%d,%.2f,%.2f,%.2f,%.2f\n',rn{r},jJ,size(q,1),mean(q(:,4)>1),min(q(:,4)),max(q(:,4)),mean(~isnan(q(:,6)))); end, end
for r = 1:2, for jJ = c0.jJgrid(2:4), for h = 0:2, q = QB(QB(:,1)==r & QB(:,2)==jJ & QB(:,4)==h,:); fprintf(f,'B,%s,%g,same kind: %s,%d,%.2f,%.2f,%.2f,\n',rn{r},jJ,c0.kindNames{h+1},size(q,1),mean(q(:,3)>1),min(q(:,3)),max(q(:,3))); end, end, end
fclose(f); type(fullfile(out,'multiverse_summary.csv'));
end
