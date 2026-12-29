function S = prepareNgsim(file,cfg,geom)
%PREPARENGSIM  Read one NGSIM freeway file and return compact 10 Hz arrays (SI).
%   S = PREPARENGSIM(FILE,CFG,GEOM) accepts the original 18-column .txt file or
%   the comma separated variant. Rows are sorted by vehicle, then by frame.
%
%   GEOM (optional) maps Global_X/Global_Y to road coordinates, see
%   FITROADGEOMETRY. It is needed for mirrors whose Local_X/Local_Y have been
%   smoothed with a NON-CAUSAL filter: smoothed positions contain information
%   from the future and must never enter a forecaster's input.

[~,~,ext] = fileparts(file);
if strcmpi(ext,'.csv')
    M = dlmread(file,',',1,0); %#ok<DLMRD>  (works in MATLAB and Octave)
else
    M = load(file,'-ascii');
end
M = sortrows(M(:,[1 2 4 5 6 7 8 9 11 14]),[1 2]);
%              1 2 3 4  5  6  7  8 9  10
%              id fr t lx ly gx gy L cls lane
t0 = floor(min(M(:,3))/1000)*1000;
S.t     = (M(:,3)-t0)/1000;                 % s since start of file
S.t0ms  = t0;                               % epoch ms of S.t = 0
S.frame = round(M(:,3)/100) - round(t0/100);% 10 Hz index, common to all vehicles
S.veh   = M(:,1);
if nargin>2 && ~isempty(geom)
    xy = roadCoords(M(:,6:7),geom);
else
    xy = M(:,4:5);
end
S.x     = xy(:,1)*cfg.ft2m;                 % m, lateral (0 = left road edge)
S.y     = xy(:,2)*cfg.ft2m;                 % m, longitudinal, FRONT of vehicle
S.len   = M(:,8)*cfg.ft2m;
S.cls   = M(:,9);
S.lane  = M(:,10);
S.source= file;

% segment id: a new segment starts at a new vehicle or at a frame gap
brk     = [true; diff(S.veh)~=0 | diff(S.frame)~=1];
S.seg   = cumsum(brk);
end
