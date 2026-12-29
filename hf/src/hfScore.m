function s = hfScore(r,j,m,L,H)
%HFSCORE  Warning score of method M for every sample of a run.
%   1 jerk now  2 leader now  3 constant speed  4 constant acceleration  5 GRU
%   6 GRU with interval  7 true future (yardstick, not available in a car)
if m==1, s = abs(j); return, end
if m==2, s = abs(double(r.aT)); return, end
b = round(L/0.5)+1:round(H/0.5); f = {[],[],1,2,3,3:5,6}; q = double(r.q(:,b,f{m}))/20; s = max(reshape(q,size(q,1),[]),[],2);
end
