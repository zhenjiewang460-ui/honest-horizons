function [C,names] = v2Controllers(set)
%V2CONTROLLERS  Controllers of the V2 stress tests.
%   C.par      row [mode Tg hPrev k2 k1 s0 fallback aOn aB], see ACCPARAMETERS
%   C.seed     training seed of the network (weights stored for 1, 2 and 3)
%   C.online   1 online intervals, 0 fixed intervals     C.leaders  visible leaders
%   SET 'ablation' S1-S3, 'events' S4-S5, 'tune' choice of the guard on block B,
%   'guard' the repair S10.
a = accConditions(); off = [-99 -1]; g = guardLevel(); r = [a(2,:) 0 off]; p = [a(5,:) 1 off]; b = p; b(1) = 2; one = @(n) ones(1,n);
switch set
    case 'ablation'
        C.par = [r;p;b;a(5,:) 0 off;p;p;p;p;a(3,:) 1 off]; C.seed = [1 1 1 1 1 1 2 3 1]; C.online = [1 1 1 1 0 1 1 1 1]; C.leaders = [4 4 4 4 4 1 4 4 4];
        names = {'reactive, tuned','repaired (GRU + bound + fallback)','  without bound','  without fallback (V1 frozen)','  fixed intervals','  one visible leader','  training seed 2','  training seed 3','preview, constant speed'};
    case 'events'
        C.par = [r;p;b;a(3,:) 1 off]; names = {'reactive, tuned','repaired (GRU + bound + fallback)','  without bound','preview, constant speed'};
    case 'tune'
        C.par = [r;repmat(p,7,1)]; C.par(3:8,8:9) = [-1 -1;-1.5 -1;-2 -1;-1 -2;-1.5 -2;-2 -2]; names = {'reactive, tuned','no guard','aOn -1.0, aB -1','aOn -1.5, aB -1','aOn -2.0, aB -1','aOn -1.0, aB -2','aOn -1.5, aB -2','aOn -2.0, aB -2'};
    case 'guard'
        C.par = [r;p]; C.par(2,8:9) = g; names = {'reactive, tuned','V2: GRU + bound + fallback + guard'};
end
n = size(C.par,1); if ~isfield(C,'seed'), C.seed = one(n); C.online = one(n); C.leaders = 4*one(n); end
end
