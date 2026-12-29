function O = hf2_need()
%HF2_NEED  How good would the forecast have to be for a warning? (HW2, docs/PROTOCOL_HF2.md)
%   Threshold on block B, result on block C, 60 cars. The error of the GRU is reduced with the true
%   future, see HF2_MAKE_NEED. 0 and 100 % are the stored values of V2.4-HF.
c = hf2Candidates(); [X,g] = hfLoad('none'); k = g(:,2)<3 & g(:,1)<3; X = X(k); g = g(k,:); hhSeed(13); d = fullfile(projectRoot(),'hf2','data'); F = dir(fullfile(d,'need_*.mat')); Y = {};
for i = 1:numel(F), q = load(fullfile(d,F(i).name)); Y = [Y q.Y]; end %#ok<AGROW>
key = cellfun(@(r) sprintf('%s%d_%d',r.block,r.ctrl,r.veh),Y,'UniformOutput',false); blocks = {'B','C'}; cn = {'reactive','preview, accepted'};
W = {'1 to 4 s',1,4,1;'3 to 5 s',3,5,1;'expected 3 to 4 s, right 3 to 5 s',3,4,1}; share = [0 25 50 75 100];
f = fopen(fullfile(projectRoot(),'hf2','results','need.csv'),'w'); fprintf(f,'window,controller,share of the GRU error left [%%],threshold from B,jolts,recall,precision,chance recall,false alarms per min\n');
for w = 1:3, b = round(W{w,2}/0.5)+1:round(W{w,3}/0.5); for a = 1:2, for h = 1:5
    s = cell(numel(X),1); for i = find(g(:,2)==a)'
        if h==1, q = X{i}.q(:,b,6); elseif h==5, q = X{i}.q(:,b,3); else, y = Y{strcmp(key,sprintf('%s%d_%d',blocks{g(i,1)},a,g(i,3)))}; q = y.q(:,b-2,h-1); end
        s{i} = max(double(q)/20,[],2); end
    r = hf2Warn(X,g,a,s,W{w,2},W{w,3},W{w,4},c,[]); O(w,a,h,:) = [r.recall r.precision]; %#ok<AGROW>
    fprintf(f,'"%s","%s",%d,%.2f,%d,%.3f,%.3f,%.3f,%.2f\n',W{w,1},cn{a},share(h),r.th,r.n(1),r.recall,r.precision,r.chance,r.falsePerMin);
end, end, end
fclose(f); type(fullfile(projectRoot(),'hf2','results','need.csv'));
end
