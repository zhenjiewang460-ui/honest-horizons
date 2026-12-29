function w = hfIssue(score,j,th,H,c,last)
%HFISSUE  Samples at which a warning is issued. Uses the past and the present only.
%   A warning stays valid for H+c.tol seconds. Meanwhile, and during a jolt, no new one is issued.
w = []; k = c.warm; ok = score>th & abs(j)<=c.jJ; ok(last+1:end) = false;
while k<=last
    i = find(ok(k:last),1); if isempty(i), break, end
    w(end+1) = k+i-1; k = w(end)+round((H+c.tol)/c.Ts); %#ok<AGROW>
end
end
