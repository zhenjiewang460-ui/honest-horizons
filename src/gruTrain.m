function M = gruTrain(Q,Z,Y,opt)
%GRUTRAIN  Train the GRU with Adam and a cosine learning-rate schedule.
%   Q windows x time x features, Z windows x static features, Y windows x outputs.
%   All normalisation constants come from the training windows handed in here.
hhSeed(opt.seed);
[m,T,F] = size(Q);
q = reshape(Q,m*T,F); M.qm = mean(q,1); M.qs = std(q,0,1); M.qs(M.qs<1e-6)=1;
M.zm = mean(Z,1); M.zs = std(Z,0,1); M.zs(M.zs<1e-6)=1;
M.ym = mean(Y,1); M.ys = std(Y,0,1);
q = bsxfun(@rdivide,bsxfun(@minus,q,M.qm),M.qs);
X = permute(reshape(single(q),m,T,F),[3 1 2]);
S = single(bsxfun(@rdivide,bsxfun(@minus,Z,M.zm),M.zs))';
D = single(bsxfun(@rdivide,bsxfun(@minus,Y,M.ym),M.ys))';
N = gruInit(F,size(Z,2),opt.nH,opt.nD,size(Y,2));
f = fieldnames(N);
for j = 1:numel(f), m1.(f{j}) = 0*N.(f{j}); m2.(f{j}) = 0*N.(f{j}); end
B = opt.batch; nb = floor(m/B); it = 0; tot = nb*opt.epochs; M.loss = zeros(opt.epochs,1);
for ep = 1:opt.epochs
    p = randperm(m); L = 0;
    for b = 1:nb
        i = p((b-1)*B+(1:B)); it = it+1;
        lr = opt.lr*(0.5+0.5*cos(pi*it/tot))*min(1,it/200);
        [l,G] = gruLossGrad(N,X(:,i,:),S(:,i),D(:,i),opt.wd); L = L+double(l);
        g2 = 0; for j = 1:numel(f), g2 = g2+sum(double(G.(f{j})(:)).^2); end
        c = single(min(1,1/sqrt(g2)));
        for j = 1:numel(f)
            g = G.(f{j})*c;
            m1.(f{j}) = 0.9*m1.(f{j})+0.1*g;  m2.(f{j}) = 0.999*m2.(f{j})+0.001*g.^2;
            N.(f{j}) = N.(f{j})-single(lr*sqrt(1-0.999^it)/(1-0.9^it))*m1.(f{j})./(sqrt(m2.(f{j}))+1e-8);
        end
    end
    M.loss(ep) = L/nb;
    if opt.verbose, fprintf('  epoch %2d  loss %.4f\n',ep,M.loss(ep)); end
end
M.N = N; M.opt = opt;
end
