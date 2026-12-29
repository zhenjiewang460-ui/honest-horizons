function r = scoreRmse(P,Y,cfg)
%SCORERMSE  RMSE [m] at 1,2,3,4,5 s and averaged over the whole horizon.
e2 = mean((P-Y).^2,1);
r  = sqrt([e2(5:5:25) mean(e2)]);
end
