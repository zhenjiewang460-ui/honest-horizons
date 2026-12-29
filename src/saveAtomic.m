function saveAtomic(f,W) %#ok<INUSD>
%SAVEATOMIC  Save variable W so that parallel processes never see half a file.
t = [f '.' sprintf('%d',floor(now*86400000)) '_' sprintf('%06d',floor(rand*1e6)) '.tmp.mat']; %#ok<TNOW1>
save(t,'W','-v7'); movefile(t,f);
end
