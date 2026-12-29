%STARTUP_HH  Put the project folders on the path (works from any folder).
r_ = fileparts(mfilename('fullpath'));
addpath(r_,fullfile(r_,'src'),fullfile(r_,'src','plot'),fullfile(r_,'experiments'),fullfile(r_,'simulink'),fullfile(r_,'toolbox'),fullfile(r_,'tests'),fullfile(r_,'tools'),fullfile(r_,'video'));
clear r_
