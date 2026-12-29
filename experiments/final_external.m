function R = final_external()
%FINAL_EXTERNAL  Verdicts on H7 and H8 with the rules of docs/PROTOCOL.md, addendum.
%   Needs FINAL_EVALUATE for C2, I1, I2 and I3. Coverage is pooled over the windows
%   of the three I-80 recordings; closed-loop runs are pooled over their vehicles.
root = projectRoot(); N = {'I1','I2','I3'}; n = zeros(1,3); st = zeros(3,3); on = st; w = {'refuted','supported'};
f = fopen(fullfile(root,'results','external_verdicts.csv'),'w'); fprintf(f,'hypothesis,data,verdict,evidence\n');
for i = 1:3
    T = load(fullfile(root,'cache',['final_' N{i} '.mat'])); G{i} = T.F; n(i) = T.F.nWin; %#ok<AGROW>
    st(i,:) = T.F.unc.cov(2,[5 15 25]); on(i,:) = T.F.unc.cov(4,[5 15 25]);
end
s = n*st/sum(n); c = n*on/sum(n); r7 = @(s,c) max(abs(s-0.9))>0.03 && max(abs(c-0.9))<=0.03;
say(f,'H7','I-80 pooled',w{1+r7(s,c)},sprintf('static coverage %.3f %.3f %.3f; online %.3f %.3f %.3f',s,c));
for i = 1:3, say(f,'H7',N{i},w{1+r7(st(i,:),on(i,:))},sprintf('static coverage %.3f %.3f %.3f; online %.3f %.3f %.3f',st(i,:),on(i,:))); end
T = load(fullfile(root,'cache','final_C2.mat')); L = {T.F.loop{1}.M,cat(1,G{1}.loop{1}.M,G{2}.loop{1}.M,G{3}.loop{1}.M)}; D = {'US-101 unseen minutes','I-80 pooled'};
for k = 1:2
    for m = [5 6]
        M = L{k}; a = squeeze(mean(M,1)); d = a(:,m)-a(:,2); r = a(3,m)/a(3,2)-1; md = squeeze(min(M(:,7,:),[],1));
        h = {'H5','H8'}; h = h{m-4}; ok = r<=-0.20 && d(5)<=0.1 && d(2)<=0 && md(m)>=md(2);
        say(f,h,D{k},w{1+ok},sprintf('%d runs; rms jerk %+.0f %% (%.3f to %.3f); mean time gap %+.2f s; time below 0.9 s %+.2f points; smallest distance %.2f m vs %.2f m',size(M,1),100*r,a(3,2),a(3,m),d(5),100*d(2),md(m),md(2)));
    end
end
fclose(f); R = struct('static',st,'online',on,'pooledStatic',s,'pooledOnline',c);
end
function say(f,h,d,v,e), fprintf(f,'%s,%s,%s,"%s"\n',h,d,v,e); fprintf('%s %-22s %-10s %s\n',h,d,v,e); end
