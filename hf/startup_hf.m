function startup_hf()
%STARTUP_HF  Put the project and the human factors add-on (this folder) on the path.
%   No file of the accepted project is changed, replaced or hidden by the add-on.
r = fileparts(mfilename('fullpath')); p = fileparts(r);
addpath(p); startup_hh; addpath(r,fullfile(r,'src'),fullfile(r,'tests'),fullfile(r,'author'));
end
