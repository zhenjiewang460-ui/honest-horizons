function ok = hf2_author_check()
%HF2_AUTHOR_CHECK  Checks the author's own choice (HF2AUTHORCHOICE). Written with AI (Claude); Dot added recognition of kind only.
%   It does not judge the change. It checks that a parameter was changed, that the values worked out by
%   hand agree, and shows what the change does to the stored rides.
c0 = hf2Candidates(); [c,r] = hf2AuthorChoice(c0); x = [0.1 0.2 0.5 1 2 4]; ok = true;
changed = [max(abs(c.curve(x)-c0.curve(x)))>1e-9 c.beta~=c0.beta c.tau~=c0.tau c.kind~=c0.kind]; nm = {'curve','beta','tau','kind'};
if ~any(changed) || isempty(r.what) || isempty(r.why) || any(isnan([r.handAI r.handMy]))
    disp('NOT DONE YET: the author''s own change is open, see hf2/author/练习说明.md'); ok = false;
    fprintf('  author-specified change: %s\n  record: %s\n  values by hand: %d of 6\n',yes(any(changed)),yes(~isempty(r.what) && ~isempty(r.why)),sum(~isnan([r.handAI r.handMy]))); return
end
fprintf('changed: %s\n',strjoin(nm(changed),', ')); q = hf2AuthorSignal();
say(max(abs(r.handAI-second(q,c0)))<0.005,'values by hand with the candidates');
say(max(abs(r.handMy-second(q,c)))<0.005,'values by hand with my change');
y = c.curve([0 x]); note(all(diff(y)>=0),'Q1: longer calm, stronger effect'); note(y(4)>0.5*y(5),'Q2: fast at first'); note(y(6)-y(5)<0.15*max(y(5),eps),'Q3: nearly settled after 10 s'); note(c.beta>0 && c.beta<1,'Q5: both matter, the peak more');
[R0,g] = hf2Stored(c0); R1 = hf2Stored(c); f = fopen(fullfile(projectRoot(),'hf2','author','author_result.csv'),'w'); fprintf(f,'road,version,preview / reactive: M,preview / reactive: M*S,preview / reactive: B\n'); rn = {'US-101',[2 3];'I-80',4:6};
for a = 1:2, I = hf2Rows(g,rn{a,2}); for v = 1:2, if v==1, R = R0; n = 'AI candidate'; else, R = R1; n = 'author'; end
    s = zeros(2,3); for k = 1:2, for i = I(:,k)', s(k,:) = s(k,:)+[sum(R(i).M) sum(R(i).M.*R(i).S) sum(R(i).B)]; end, end, s = s(2,:)./s(1,:); fprintf(f,'%s,%s,%.3f,%.3f,%.3f\n',rn{a,1},n,s); fprintf('%-7s %-13s preview / reactive: M %.2f  M*S %.2f  B %.2f\n',rn{a,1},n,s); end, end
fclose(f); if ok, disp('AUTHOR CHANGE CHECKED'); else, disp('AUTHOR CHANGE NOT PASSED'); end
    function say(t,s), w_ = {'FAIL','PASS'}; fprintf('%-45s %s\n',s,w_{1+t}); ok = ok && t; end
    function note(t,s), w_ = {'differs from your answer, write down why','agrees'}; fprintf('%-45s %s\n',s,w_{1+t}); end
end
function v = second(j,c), V = hf2Events(j,c); [M,S] = hf2Startle(j,V,c); B = hf2Recurrence(V,c); v = [M(2) S(2) B(2)]; end
function s = yes(t), w = {'no','yes'}; s = w{1+(t>0)}; end
