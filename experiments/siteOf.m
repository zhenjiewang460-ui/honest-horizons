function [file,lim,cfg] = siteOf(name,cfg)
%SITEOF  File, usable time range and site geometry of a recording block.
%   A B C     US-101 Los Angeles, 07:50-08:35, five through lanes, 640 m
%   Corig C2  original file of 08:20-08:35: the scored part and the unseen rest
%   I1 I2 I3  I-80 Emeryville, 16:00-16:15, 17:00-17:15, 17:15-17:30, six
%             through lanes (lane 1 is a carpool lane), about 500 m
if name(1)=='I'
    file = ['i80_' name '.mat']; cfg.sectionEnd = 500; cfg.nThrough = 6;
else
    file = ['us101_' name '.mat']; if strcmp(name,'C2'), file = 'us101_Corig.mat'; end
end
file = fullfile(projectRoot(),'data','processed',file);
lim = blockLimits(name);
end
