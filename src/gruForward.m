function [Yh,C] = gruForward(N,X,S)
%GRUFORWARD  Forward pass. X is nF x B x T, S is nS x B, YH is nO x B.
nH = size(N.R,2); [~,B,T] = size(X);
ir = 1:nH; iu = nH+ir; ic = 2*nH+ir;
h = zeros(nH,B,class(X));
keep = nargout>1;
if keep
    ch = cell(1,T+1); cr = cell(1,T); cz = cr; cc = cr; cq = cr; ch{1} = h;   % cells avoid copies
end
for t = 1:T
    a = N.W*X(:,:,t)+N.b;
    k = N.R*h;
    r = 1./(1+exp(-(a(ir,:)+k(ir,:))));
    z = 1./(1+exp(-(a(iu,:)+k(iu,:))));
    q = k(ic,:);
    c = tanh(a(ic,:)+r.*q);
    h = (1-z).*h+z.*c;
    if keep, ch{t+1}=h; cr{t}=r; cz{t}=z; cc{t}=c; cq{t}=q; end
end
e  = [h; S];
u  = tanh(N.D*e+N.d);
Yh = N.O*u+N.o;
if keep
    C.h = ch; C.r = cr; C.z = cz; C.c = cc; C.q = cq; C.e = e; C.u = u;
end
end
