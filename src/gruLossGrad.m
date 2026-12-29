function [loss,G] = gruLossGrad(N,X,S,Y,wd)
%GRULOSSGRAD  Mean squared error and its gradient (back-propagation through time).
%   The gradient is checked against finite differences in tests/run_tests.m.
nH = size(N.R,2); T = size(X,3);
[Yh,C] = gruForward(N,X,S);
E  = Yh-Y; n = numel(E);
loss = sum(E(:).^2)/n;
dY = 2*E/n;
G.O = dY*C.u'; G.o = sum(dY,2);
du = (N.O'*dY).*(1-C.u.^2);
G.D = du*C.e'; G.d = sum(du,2);
de = N.D'*du; dh = de(1:nH,:);
gW = 0; gR = 0; gb = 0;
for t = T:-1:1
    r = C.r{t}; z = C.z{t}; c = C.c{t}; q = C.q{t}; hp = C.h{t};
    dc = dh.*z.*(1-c.^2);
    dz = dh.*(c-hp).*z.*(1-z);
    dr = dc.*q.*r.*(1-r);
    dA = [dr; dz; dc]; dK = [dr; dz; dc.*r];
    gW = gW+dA*X(:,:,t)'; gb = gb+sum(dA,2); gR = gR+dK*hp';
    dh = dh.*(1-z)+N.R'*dK;
end
G.W = gW; G.R = gR; G.b = gb;
f = {'W','R','D','O'};
for j = 1:4, G.(f{j}) = G.(f{j})+wd*N.(f{j}); end
end
