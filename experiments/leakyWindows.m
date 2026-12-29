function W = leakyWindows(name,w,cfg)
%LEAKYWINDOWS  Windows with zero-phase smoothed INPUTS (audit condition only).
f = fullfile(projectRoot(),'cache',sprintf('win_%s_sg%d.mat',name,w));
if exist(f,'file'), T = load(f); W = T.W; return, end
[file,lim,cfg] = siteOf(name,cfg);
W = blockWindows(file,cfg,lim,w,'leaky'); saveAtomic(f,W);
end
