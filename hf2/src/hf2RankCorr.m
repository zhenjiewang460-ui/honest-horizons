function r = hf2RankCorr(x,y)
%HF2RANKCORR  Spearman rank correlation, ties share their mean rank.
a = rk(x(:)); b = rk(y(:)); a = a-mean(a); b = b-mean(b); r = sum(a.*b)/sqrt(sum(a.^2)*sum(b.^2));
end
function r = rk(x), [~,~,k] = unique(x); n = accumarray(k(:),1); e = cumsum(n); r = e(k(:))-(n(k(:))-1)/2; end
