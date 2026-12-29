function W = loadWindows(name,cfg)
%LOADWINDOWS  Windows of a block with the embargo applied (cached on disk).
%   A 07:50-08:05 train | B 08:05-08:20 development/calibration | C 08:20-08:35
%   locked test. The files overlap in clock time by ~90 s and may share a few
%   vehicles under different ids, therefore A stops 60 s before B starts.
root = projectRoot(); f = fullfile(root,'cache',['win_' name '.mat']);
if exist(f,'file'), T = load(f); W = T.W; return, end
[file,lim,cfg] = siteOf(name,cfg);
W = blockWindows(file,cfg,lim);
if ~exist(fullfile(root,'cache'),'dir'), mkdir(fullfile(root,'cache')); end
saveAtomic(f,W);
end
