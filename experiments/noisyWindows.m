function W = noisyWindows(name,sig,cfg)
%NOISYWINDOWS  Windows whose inputs come from measurements with extra noise.
f = fullfile(projectRoot(),'cache',sprintf('win_%s_n%03d.mat',name,round(100*sig)));
if exist(f,'file'), T = load(f); W = T.W; return, end
[file,lim,cfg] = siteOf(name,cfg);
W = blockWindows(file,cfg,lim,[],'causal',sig);
saveAtomic(f,W);
end
