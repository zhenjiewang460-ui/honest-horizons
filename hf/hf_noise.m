function hf_noise()
%HF_NOISE  Two checks of what the jerk in this study can mean.
%   1 Jerk of the recorded drivers depends on the smoothing of the video positions.
%   2 Simulated jerk with raw and with smoothed positions of the followed cars (block C).
c = hfCandidates(); cfg = hhConfig(); S = loadBlock(siteOf('C',cfg)); v = loopVehicles(S,'C',cfg,60); f = fopen(fullfile(projectRoot(),'hf','results','noise.csv'),'w'); fprintf(f,'case,rms,share above jS,p99,jolts per min\n');
for w = [11 21 31 41], j = []; n = 0; y = sgSmooth(S.y,S.seg,w);
    for i = 1:numel(v), r = find(S.veh==v(i)); x = diff(y(r),3)/c.Ts^3; x = x((w+1)/2:end-(w+1)/2); j = [j;x]; n = n+size(hfEpisodes(abs(x)>c.jJ,c.Ts,c.sep,0),1); end %#ok<AGROW>
    put(f,sprintf('recorded drivers, smoothed over %.1f s',w/10),j,n,c);
end
cn = {'reactive','preview, accepted','preview, guard off'}; for k = {'none','smooth'}, [X,g] = hfLoad(k{1}); for a = 1:3, j = []; n = 0; for i = find(g(:,1)==2 & g(:,2)==a)', x = hfJerk(double(X{i}.a),c.Ts); x = x(c.warm:end); j = [j;x]; n = n+size(hfEpisodes(abs(x)>c.jJ,c.Ts,c.sep,0),1); end %#ok<AGROW>
    put(f,sprintf('%s, %s positions',cn{a},strrep(strrep(k{1},'none','raw'),'smooth','smoothed')),j,n,c); end, end
fclose(f);
end
function put(f,t,j,n,c), s = sort(abs(j)); fprintf(f,'"%s",%.3f,%.3f,%.3f,%.3f\n',t,sqrt(mean(j.^2)),mean(s>c.jS),s(ceil(0.99*numel(s))),n/numel(j)*60/c.Ts); end
