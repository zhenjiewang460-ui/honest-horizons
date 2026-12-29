function R = ridgeFit(Z,Y,lam)
%RIDGEFIT  Multi-output ridge regression on standardised inputs.
R.mu = mean(Z,1); R.sd = std(Z,0,1); R.sd(R.sd<1e-9) = 1;
X = bsxfun(@rdivide,bsxfun(@minus,Z,R.mu),R.sd);
R.b0 = mean(Y,1);
R.B  = (X'*X+lam*size(X,1)*eye(size(X,2)))\(X'*bsxfun(@minus,Y,R.b0));
end
