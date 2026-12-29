function ok = author_test()
%AUTHOR_TEST  Properties that any sensible AUTHORJOLTCONTRAST must have.
%   The tests do not know which definition you choose. They only catch errors of thinking and of
%   programming. Lines 8 and 9 are yours: replace NaN by the values you worked out by hand.
%   Written with AI (Claude), except the values in EXPECTED.
Ts = 0.1; ok = true; B = @(a) a*repmat([1;1;-1;-1],50,1); w = [3;3;-1.5;-1.5;-1.5;-1.5]; z = zeros(100,1); f = @(j,k) authorJoltContrast(j(:),Ts,k(:));
try
    q = f([B(0);w;z],201);
catch e
    if strcmp(e.identifier,'HF:authorOpen'), fprintf('NOT DONE YET: %s\n',e.message); ok = false; return, end
    rethrow(e);
end
calm = [B(0.1);w;z]; rough = [B(0.8);w;z]; a = f(calm,201); b = f(rough,201);
say(1,'the same jolt is more abrupt after a calm phase than after a rough one',a>b);
say(2,'a jolt after perfect calm gives a finite number (no division by zero)',isscalar(q) && isfinite(q));
say(3,'a larger jolt after the same ride does not give a smaller number',f([B(0.1);2*w;z],201)>=a);
say(4,'what happens more than 3 s after the jolt does not matter',abs(f([B(0.1);w;zeros(30,1);sin((1:70)')],201)-a)<1e-12);
say(5,'the sign does not matter: braking and accelerating count alike',abs(f(-calm,201)-a)<1e-12);
say(6,'two jolts give two numbers, no jolt gives none',isequal(size(f([B(0.1);w;z;w;z],[201;307])),[2 1]) && isempty(f(calm,zeros(0,1))));
say(7,'a jolt at the very start does not stop the program',isscalar(f([w;z],1)));
T = hfTwins(); c = hfCandidates(); k = @(i) firstJolt(T(i).j,c); fprintf('   synthetic pair 3: jolt in the rough phase %.3f, jolt after calm %.3f\n',f(T(5).j,k(5)),f(T(6).j,k(6)));
expected = [NaN NaN];                       % <<< AUTHOR: values worked out by hand for the two signals CALM and ROUGH
say(8,'signal "calm" gives the value worked out by hand',abs(a-expected(1))<1e-6);
say(9,'signal "rough" gives the value worked out by hand',abs(b-expected(2))<1e-6);
if ok, fprintf('AUTHOR MODULE PASSED\n'); else, fprintf('AUTHOR MODULE NOT PASSED\n'); end
    function say(i,s,t), w_ = {'FAIL','PASS'}; fprintf('%d %-75s %s\n',i,s,w_{1+(t>0)}); ok = ok && t; end
end
function k = firstJolt(j,c), E = hfEpisodes(abs(j)>c.jJ,c.Ts,c.sep,0); k = E(1,1); end
