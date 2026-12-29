function P = ridgePredict(R,Z)
%RIDGEPREDICT  Evaluate a model returned by RIDGEFIT.
X = bsxfun(@rdivide,bsxfun(@minus,Z,R.mu),R.sd);
P = bsxfun(@plus,X*R.B,R.b0);
end
