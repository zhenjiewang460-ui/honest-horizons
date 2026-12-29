function startup_hf2()
%STARTUP_HF2  Put the project, the accepted add-on hf/ (V2.4-HF R2) and this folder on the path.
%   Nothing in the project or in hf/ is changed, replaced or hidden.
r = fileparts(mfilename('fullpath')); p = fileparts(r);
assert(exist(fullfile(p,'hf','startup_hf.m'),'file')==2,'folder hf/ (V2.4-HF R2) is missing next to hf2/');
addpath(fullfile(p,'hf')); startup_hf; addpath(r,fullfile(r,'src'),fullfile(r,'tests'),fullfile(r,'author'));
end
