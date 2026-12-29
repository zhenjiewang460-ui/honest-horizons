function [Hn,z,vis] = hhStepFeatures(H,X,idn,len,ctx,Kvis,maxGap) %#codegen
%HHSTEPFEATURES  Rolling 3 s history (8 x 31 at 10 Hz) and scene features (1 x 25).
%   Same definitions as FEATSEQ/FEATSTATIC, evaluated for a single vehicle;
%   tests/run_tests.m compares both on recorded windows.
%   len 1x5 vehicle lengths; ctx = [gapF dvF hasF vL hasL vR hasR];
%   Kvis number of leaders the ego vehicle may use (4 = V2X, 1 = radar only).
v = X(2,1); y = X(1,1);
vis = zeros(1,4); py = y; open = true;
for k = 1:4
    g = X(1,k+1)-len(k+1)-py;
    if open && k<=Kvis && idn(k+1)~=0 && g<maxGap, vis(k) = 1; else, open = false; end
    py = X(1,k+1);
end
q = [v; X(3,1); X(2,6); X(1,6); maxGap; 0; 0; 0];
if vis(1)>0
    q(5) = min(max(X(1,2)-len(2)-y,0),maxGap);
    q(6) = X(2,2)-v; q(7) = X(3,2); q(8) = 1;
end
Hn = [H(:,2:end) q];
z = zeros(1,25); cl = 0;
for k = 1:4
    cl = cl+len(k+1); b = (k-1)*4;
    z(b+2) = 60*k;
    if vis(k)>0
        z(b+1) = 1; z(b+2) = min(X(1,k+1)-y-cl,60*k);
        z(b+3) = X(2,k+1)-v; z(b+4) = X(3,k+1);
    end
end
z(17) = ctx(3); z(18) = 60; if ctx(3)>0, z(18) = min(ctx(1),60); z(19) = ctx(2); end
z(20) = ctx(5); if ctx(5)>0, z(21) = ctx(4)-v; end
z(22) = ctx(7); if ctx(7)>0, z(23) = ctx(6)-v; end
z(24) = len(1);
end
