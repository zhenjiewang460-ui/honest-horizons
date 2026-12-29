function [p,s] = hhStepPredictor(H,z,n,W,R,b,D,d,O,o,nq,nz,ny,Us,Ub) %#codegen
%HHSTEPPREDICTOR  GRU forecast and expected error scale for one vehicle.
%   p  1x25 displacement forecast [m] at 0.2 ... 5.0 s,  s 1x25 error scale [m]
%   n  samples since start; before 4 s of data a constant-speed forecast with a
%      wide scale is returned.
%   Weights as in GRUINIT; nq/nz/ny are 2-row [mean; s.d.] normalisers;
%   Us (27 x 29: input mean, input s.d., 25 rows of coefficients) and Ub (1 x 25)
%   hold the scale model of SCALEFIT.
h  = (1:25)*0.2; v = H(1,end);
nH = size(R,2); p = v*h; s = 0.3+0.5*h;
if n<41, return, end
Q = H(:,1:2:31); Q(4,:) = Q(4,:)-H(4,end);
hs = zeros(nH,1);
for t = 1:16
    x = (Q(:,t)-nq(1,:)')./nq(2,:)';
    a = W*x+b; k = R*hs;
    r  = 1./(1+exp(-(a(1:nH)+k(1:nH))));
    u  = 1./(1+exp(-(a(nH+1:2*nH)+k(nH+1:2*nH))));
    c  = tanh(a(2*nH+1:3*nH)+r.*k(2*nH+1:3*nH));
    hs = (1-u).*hs+u.*c;
end
e  = [hs; (z(:)-nz(1,:)')./nz(2,:)'];
f  = O*tanh(D*e+d)+o;
p  = v*h+(f(1:25)'.*ny(2,1:25)+ny(1,1:25));
p  = max(p,0);
% ---- error scale: regime dummies as in REGIMEOF ------------------------------
g1 = 0; g2 = 0; g3 = 0; g4 = 0; a0 = H(2,end);
if z(1)==0 || z(2)/max(v,1)>3.5, g1 = 1;
elseif a0<-0.5, g2 = 1;
elseif a0>0.5, g3 = 1;
elseif v<5, g4 = 1;
end
zz = [z g1 g2 g3 g4];
s  = exp(((zz-Us(1,:))./Us(2,:))*Us(3:27,:)'+Ub);
end
