function O = hf_warning()
%HF_WARNING  Could the car have announced its own jolts? (HF3, docs/PROTOCOL_HF.md)
%   Thresholds are set on block B and used unchanged on C, C2 and I-80. Every table is written for
%   the protocol as first written (tol 0 s) and for amendment 1 (tol 1 s).
c = hfCandidates(); [X,g] = hfLoad('none'); out = fullfile(projectRoot(),'hf','results'); mn = {'jerk now','leader now','constant speed','constant acceleration','GRU','GRU with interval','true future (yardstick)'};
cn = {'reactive','preview, accepted'}; k = find(g(:,2)<3); X = X(k); g = g(k,:); n = numel(X); J = cell(n,1); len = zeros(n,1); for i = 1:n, J{i} = hfJerk(double(X{i}.a),c.Ts); len(i) = X{i}.n; end
grid = [0.1:0.1:3 3.25:0.25:8]; sets = {'US-101, C and C2',[2 3];'I-80',4:6;'all test runs',2:6}; rule = {'protocol','amended'}; hhSeed(2);
f = fopen(fullfile(out,'warning_main.csv'),'w'); fprintf(f,'rule,group,controller,score,threshold from B,jolts,recall,recall low,recall high,precision,precision low,precision high,warnings per min,time under warning,median lead [s],late warnings,chance recall,p of chance\n');
u = fopen(fullfile(out,'warning_curve.csv'),'w'); fprintf(u,'rule,controller,score,threshold,jolts,recall,precision,warnings per min\n');
for z = 1:2, c.tol = z-1; last = lastOf(len,c.H,c); e = jolts(J,c); for a = 1:2, for m = 1:7
    S = cell(n,1); for i = find(g(:,2)==a)', S{i} = hfScore(X{i},J{i},m,c.Lmin,c.H); end
    th = pick(S,J,e,last,find(g(:,2)==a & g(:,1)==1),grid,c.Lmin,c.H,c); O.th(z,a,m) = th;
    for s = 1:3, t = find(g(:,2)==a & ismember(g(:,1),sets{s,2})); [N,lead,wn] = count(S,J,e,last,t,th,c.Lmin,c.H,c); v = sum(N,1); r = [v(2)/v(1) v(4)/max(v(3),1)];
        b = randi(numel(t),numel(t),1000); q = @(y) reshape(N(b,y),size(b)); R = sort(sum(q(2))./max(sum(q(1)),1)); P = sort(sum(q(4))./max(sum(q(3)),1)); hit = zeros(200,1); x = round(c.Lmin/c.Ts); y = round((c.H+c.tol)/c.Ts);
        for i = 1:numel(t), l = last(t(i))-c.warm+1; o = e{t(i)}; o = o(o>=c.warm+y & o<=last(t(i))+x);                          % same number of warnings at shifted times
            if isempty(o) || isempty(wn{i}), continue, end, w = mod(bsxfun(@plus,wn{i}(:)'-c.warm,randi(l,200,1)),l)+c.warm; for h = o', hit = hit+any(w<h-x & w>=h-y,2); end, end
        fprintf(f,'%s,"%s","%s","%s",%.2f,%d,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.2f,%.3f,%.1f,%d,%.3f,%.3f\n',rule{z},sets{s,1},cn{a},mn{m},th,v(1),r(1),R([25 976]),r(2),P([25 976]),v(3)/v(6),v(3)*(c.H+c.tol)/60/v(6),med(lead),v(5),mean(hit)/v(1),(1+sum(hit>=v(2)))/201);
    end
    for y = grid, N = count(S,J,e,last,find(g(:,2)==a & g(:,1)>1),y,c.Lmin,c.H,c); v = sum(N,1); fprintf(u,'%s,"%s","%s",%.2f,%d,%.3f,%.3f,%.2f\n',rule{z},cn{a},mn{m},y,v(1),v(2)/v(1),v(4)/max(v(3),1),v(3)/v(6)); end
end, end, end
fclose(f); fclose(u);
f = fopen(fullfile(out,'warning_horizon.csv'),'w'); fprintf(f,'controller,score,jolt above,shortest warning time,look ahead,threshold from B,jolts,recall,precision,warnings per min,median lead\n');
V = [2 1 2;2 1 3;2 1 4;2 0.5 4;2 2 4;1.5 1 4;3 1 4]; for q = 1:size(V,1), c.jJ = V(q,1); L = V(q,2); H = V(q,3); last = lastOf(len,H,c); e = jolts(J,c); for a = 1:2, for m = 4:7                        % amended rule
    S = cell(n,1); for i = find(g(:,2)==a)', S{i} = hfScore(X{i},J{i},m,L,H); end
    th = pick(S,J,e,last,find(g(:,2)==a & g(:,1)==1),grid,L,H,c); [N,lead] = count(S,J,e,last,find(g(:,2)==a & g(:,1)>1),th,L,H,c); v = sum(N,1);
    fprintf(f,'"%s","%s",%g,%g,%g,%.2f,%d,%.3f,%.3f,%.2f,%.1f\n',cn{a},mn{m},V(q,:),th,v(1),v(2)/v(1),v(4)/max(v(3),1),v(3)/v(6),med(lead));
end, end, end
fclose(f); c = hfCandidates(); f = fopen(fullfile(out,'warning_limits.csv'),'w'); fprintf(f,'controller,score,correlation with the largest jerk 1 to 4 s ahead\n');                                   % what is lost where
for a = 1:2, for m = 1:7, A = []; for i = find(g(:,2)==a & g(:,1)>1)', k = (c.warm:5:len(i)-50)'; s = hfScore(X{i},J{i},m,c.Lmin,c.H); r = abs(J{i}); r = max(r(bsxfun(@plus,k,11:40)),[],2); A = [A;s(k) r]; end, r = corrcoef(A(:,1),A(:,2)); fprintf(f,'"%s","%s",%.2f\n',cn{a},mn{m},r(1,2)); end, end %#ok<AGROW>
fclose(f); f = fopen(fullfile(out,'warning_brake.csv'),'w'); fprintf(f,'braking of the followed car [m/s2],controller,runs with a jolt,median time from the cause to the jolt [s],share with at least 1 s,score,warned at least 1 s before the jolt,of these warnings issued before the cause\n');
for h = [4 8], [Y,G] = hfLoad('brake',h); for a = 1:2, for m = [4 6], k = 0; D = zeros(0,3);                                    % invented stop at 15 s
    for i = find(G(:,2)==a)', j = hfJerk(double(Y{i}.a),c.Ts); q = abs(j); q(1:151) = 0; E = hfEpisodes(q>c.jJ,c.Ts,c.sep,0); if isempty(E), continue, end, k = E(1,1); w = hfIssue(hfScore(Y{i},j,m,c.Lmin,c.H),j,O.th(2,a,m),c.H,c,numel(j)); w = w(w<k-10 & w>=k-50); D(end+1,:) = [(k-151)*c.Ts ~isempty(w) any(w<151)]; end %#ok<AGROW>
    fprintf(f,'%d,"%s",%d,%.1f,%.2f,"%s",%.2f,%.2f\n',h,cn{a},size(D,1),median(D(:,1)),mean(D(:,1)>1),mn{m},mean(D(:,2)),mean(D(:,3)));
end, end, end
fclose(f); O.mn = mn;
end
function e = jolts(J,c)
e = cell(size(J)); for i = 1:numel(J), j = abs(J{i}); j(1:c.warm-1) = 0; q = hfEpisodes(j>c.jJ,c.Ts,c.sep,0); e{i} = q(:,1); end
end
function l = lastOf(len,H,c), l = len-round(max(5,H+c.tol)/c.Ts); end
function th = pick(S,J,e,last,i,grid,L,H,c)
% Lowest threshold with at most c.burden warnings per minute on the development runs.
th = grid(end); for y = grid, v = sum(count(S,J,e,last,i,y,L,H,c),1); if v(3)/v(6)<=c.burden, th = y; return, end, end
end
function [N,lead,w] = count(S,J,e,last,i,th,L,H,c)
N = zeros(numel(i),6); lead = []; w = cell(numel(i),1);
for k = 1:numel(i), q = i(k); w{k} = hfIssue(S{q},J{q},th,H,c,last(q)); [N(k,:),l] = hfJudge(w{k},e{q},L,H,c,last(q)); lead = [lead;l]; end %#ok<AGROW>
end
function m = med(x), if isempty(x), m = NaN; else, m = median(x); end, end
