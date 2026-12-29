function T = exp3_style(blocks)
%EXP3_STYLE  Is "driving style" a trait of the driver or a state of the traffic?
%   (a) split-half reliability of five common style descriptors, raw and after
%       removing what the traffic around the vehicle explains,
%   (b) agreement of unsupervised style clusters between the two halves.
%   Both halves come from ONE passage of about a minute: this can refute a stable
%   trait, it cannot prove one that lasts across days.
if nargin<1, blocks = {'A','B'}; end
cfg = hhConfig(); hhSeed(cfg.seed);
if exist('OCTAVE_VERSION','builtin'), pkg load statistics; end
for b = 1:2
    S = loadBlock(fullfile(projectRoot(),'data','processed',['us101_' blocks{b} '.mat']));
    E = causalStates(S,cfg); L = sceneGraph(S,E,cfg);
    H{b} = styleHalves(S,E,L,cfg,blockLimits(blocks{b})); %#ok<AGROW>
end
nm = {'time gap','accel. s.d.','relative speed','lateral wander','coupling'};
Tr = H{1}; Te = H{2};
X = @(t) [ones(size(t,1),1) t t(:,1).^2 bsxfun(@eq,round(t(:,5)),1:4)];
C = X([Tr.T1;Tr.T2])\[Tr.F1;Tr.F2];
r1 = Te.F1-X(Te.T1)*C; r2 = Te.F2-X(Te.T2)*C; a1 = Tr.F1-X(Tr.T1)*C;
n = size(Te.F1,1); B = 1000;
for j = 1:5
    c = @(a,b) corr1(a,b);
    T.raw(j) = c(Te.F1(:,j),Te.F2(:,j)); T.adj(j) = c(r1(:,j),r2(:,j));
    d = zeros(B,2); for q = 1:B, i = randi(n,n,1); d(q,:) = [c(Te.F1(i,j),Te.F2(i,j)) c(r1(i,j),r2(i,j))]; end
    d = sort(d); T.rawCI(j,:) = d([25 975],1)'; T.adjCI(j,:) = d([25 975],2)';
end
% traffic persistence as a reference: is the TRAFFIC as stable as the driver?
T.traffic = corr1(Te.T1(:,1),Te.T2(:,1));
% clusters: centroids from the training block, labels for both halves of test vehicles
for v = 1:2
    if v==1, tr = Tr.F1; x1 = Te.F1; x2 = Te.F2; else, tr = a1; x1 = r1; x2 = r2; end
    mu = mean(tr); sd = std(tr); z = @(x) bsxfun(@rdivide,bsxfun(@minus,x,mu),sd);
    for k = 2:4
        [~,ce] = kmeans(z(tr),k,'Replicates',10);
        l1 = nearest(z(x1),ce); l2 = nearest(z(x2),ce);
        T.ari(v,k-1) = ariIndex(l1,l2); T.agree(v,k-1) = mean(l1==l2);
        p1 = accumarray(l1,1,[k 1])/n; p2 = accumarray(l2,1,[k 1])/n; T.chance(v,k-1) = p1'*p2;
    end
end
T.n = n; T.names = nm;
fprintf('vehicles %d (train %d)   traffic speed split-half r = %.2f\n',n,size(Tr.F1,1),T.traffic);
for j = 1:5
    fprintf('%-15s raw r=%.2f [%.2f %.2f]   adjusted r=%.2f [%.2f %.2f]\n',nm{j},T.raw(j),T.rawCI(j,:),T.adj(j),T.adjCI(j,:));
end
fprintf('cluster ARI raw %s | adjusted %s\n',sprintf('%.2f ',T.ari(1,:)),sprintf('%.2f ',T.ari(2,:)));
fprintf('same label  raw %s | adjusted %s | chance %s\n',sprintf('%.2f ',T.agree(1,:)),sprintf('%.2f ',T.agree(2,:)),sprintf('%.2f ',T.chance(2,:)));
save(fullfile(projectRoot(),'cache',['e3_style_' blocks{:} '.mat']),'T','-v7');
end

function c = corr1(a,b)
a = a-mean(a); b = b-mean(b); c = (a'*b)/sqrt((a'*a)*(b'*b));
end
function l = nearest(x,c)
d = zeros(size(x,1),size(c,1)); for k = 1:size(c,1), d(:,k) = sum(bsxfun(@minus,x,c(k,:)).^2,2); end
[~,l] = min(d,[],2);
end
