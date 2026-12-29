function P = gruPredict(M,Q,Z)
%GRUPREDICT  Evaluate a model returned by GRUTRAIN.
[m,T,F] = size(Q); P = zeros(m,numel(M.ym));
for s = 1:5000:m
    i = s:min(s+4999,m); n = numel(i);
    q = bsxfun(@rdivide,bsxfun(@minus,reshape(Q(i,:,:),n*T,F),M.qm),M.qs);
    X = permute(reshape(single(q),n,T,F),[3 1 2]);
    S = single(bsxfun(@rdivide,bsxfun(@minus,Z(i,:),M.zm),M.zs))';
    P(i,:) = double(gruForward(M.N,X,S))';
end
P = bsxfun(@plus,bsxfun(@times,P,M.ys),M.ym);
end
