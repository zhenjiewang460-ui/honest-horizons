function hf2_limits()
%HF2_LIMITS  Counterexamples: invented signals on which A or B say something wrong or nothing.
c = hf2Candidates(); P = hf2Pairs(); J = hf2Wave(2); z = @(s) zeros(round(10*s),1); Q = hfTwins();
f = fopen(fullfile(projectRoot(),'hf2','results','counterexamples.csv'),'w'); fprintf(f,'case,signal,jolts,A: sum of M,A: sum of M*S,B: sum,what goes wrong\n');
row('limit','peak 1.99 m/s3',[z(20);1.99*J;z(20)],c,'0.02 m/s3 decide between nothing and a jolt');
row('limit','peak 2.01 m/s3',[z(20);2.01*J;z(20)],c,'see above');
row('lasting shaking','60 s of slight jerk without a jolt',Q(2).j,c,'A and B are 0 although lasting shaking tires: use the measures of V2.4-HF as well');
row('start of the ride','jolt 2 s after the start, counted from the start',[z(2);3*J;z(20)],c,'the ride before the first sample is unknown');
d = c; d.calmStart = true; row('start of the ride','the same, calm assumed before',[z(2);3*J;z(20)],d,'see above');
s = [z(20);repmat([3*J;z(13)],6,1)]; row('visible cause','six stops in a queue, 15 s apart',s,c,'B grows although everybody sees the queue. The mechanism is about an unknown cause');
row('visible cause','two jolts without a visible cause, 15 s apart',s(1:end-600),c,'B is smaller although this is the case the author described');
row('short recording','four jolts 12 s apart, in one piece',P(6).j,c,'complete history');
row('short recording','the same, cut into two halves',[],c,'the history before the cut is lost; stored runs last about 74 s',{P(6).j(1:420),P(6).j(421:end)});
k = [z(20);J;z(1)]; row('one manoeuvre','braking and release, 3 s apart',[k*3;z(1);-3*J;z(20)],c,'two directions count as different kinds, here a sensible result');
row('one manoeuvre','braking and stronger braking, 3 s apart',[k*3;z(1);4*J;z(20)],c,'counts as a small recurrence although it may be felt as one event');
fclose(f); type(fullfile(projectRoot(),'hf2','results','counterexamples.csv'));
    function row(a,n,j,c,t,parts)
        if nargin<6, parts = {j}; end, v = zeros(1,4);
        for i = 1:numel(parts), V = hf2Events(parts{i},c); [M,S] = hf2Startle(parts{i},V,c); v = v+[size(V,1) sum(M) sum(M.*S) sum(hf2Recurrence(V,c))]; end
        fprintf(f,'%s,"%s",%d,%.2f,%.2f,%.2f,"%s"\n',a,n,v,t);
    end
end
