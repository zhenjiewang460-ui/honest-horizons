function make_transfer_figures()
%MAKE_TRANSFER_FIGURES  Frozen models on later minutes and on another highway.
root = projectRoot(); N = {'C','C2','I1','I2','I3'}; G = struct(); H = struct();
r = {'US-101, 08:20 (block C)','US-101, unseen end','I-80, 16:00','I-80, 17:00','I-80, 17:15'};
for i = 1:5
    T = load(fullfile(root,'cache',['final_' N{i} '.mat'])); F = T.F; M = {'gru','ridge','idm'};
    for j = 1:3, k = strcmp(F.model,M{j}) & F.K==4; G.m(i,j) = F.rmse(k,25); G.lo(i,j) = F.ci(k,1); G.hi(i,j) = F.ci(k,2); end
    q = [4 2]; for j = 1:2, H.m(i,j) = 100*F.unc.cov(q(j),25); H.lo(i,j) = 100*F.unc.ci5(q(j),1); H.hi(i,j) = 100*F.unc.ci5(q(j),2); end
end
figDots(G,r,{'GRU','ridge','IDM'},'RMSE at 5 s [m]','Same models, other traffic','fig9_transfer_error','%.2f');
figDots(H,r,{'online','static'},'Coverage of the 90 % interval at 5 s [%]','Do the intervals travel?','fig10_transfer_coverage','%.1f');
end
