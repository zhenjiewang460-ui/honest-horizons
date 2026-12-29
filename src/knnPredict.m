function P = knnPredict(Ztr,Ytr,Zte,k)
%KNNPREDICT  Brute-force k-nearest-neighbour regression (standardised inputs).
%   Used as a leakage probe: a memorising model profits most from a leaky split.
mu = mean(Ztr,1); sd = std(Ztr,0,1); sd(sd<1e-9)=1;
A = single(bsxfun(@rdivide,bsxfun(@minus,Ztr,mu),sd));
B = single(bsxfun(@rdivide,bsxfun(@minus,Zte,mu),sd));
a2 = sum(A.^2,2)'; P = zeros(size(B,1),size(Ytr,2));
for s = 1:500:size(B,1)
    i = s:min(s+499,size(B,1));
    D = bsxfun(@plus,sum(B(i,:).^2,2),a2)-2*B(i,:)*A';
    nb = numel(i);
    for q = 1:k                               % k passes of min beat a full sort
        [~,o] = min(D,[],2);
        P(i,:) = P(i,:)+Ytr(o,:)/k;
        D((1:nb)'+(o-1)*nb) = inf;
    end
end
end
