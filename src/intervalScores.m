function M = intervalScores(E,half,alpha,sel)
%INTERVALSCORES  Coverage, mean width and Winkler score of symmetric intervals.
if nargin<4, sel = true(size(E,1),1); end
e = abs(E(sel,:)); h = half(sel,:);
M.cov = mean(e<=h,1); M.width = mean(2*h,1);
M.winkler = mean(2*h+2/alpha*max(e-h,0),1);
end
