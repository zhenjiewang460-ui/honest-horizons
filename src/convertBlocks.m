function info = convertBlocks(raw,outDir,cfg,sel)
%CONVERTBLOCKS  Raw NGSIM files -> compact 10 Hz .mat blocks (run once).
%   RAW is an n-by-2 cell {name, file}. The first file must be an original
%   .txt file: it provides the Global -> road-coordinate map for the others.
if nargin<4, sel = 1:size(raw,1); end
A = load(raw{1,2},'-ascii');
[geom,res] = fitRoadGeometry(A(:,7:8),A(:,5:6),5);   % Global_X/Y -> Local_X/Y
info.mapStd = std(res)*cfg.ft2m;  clear A
assert(all(info.mapStd<0.2),'road map residual too large: wrong columns or site');
for b = sel
    S = prepareNgsim(raw{b,2},cfg,geom);
    D.veh  = uint16(S.veh);   D.frame = uint32(S.frame);  D.lane = uint8(S.lane);
    D.cls  = uint8(S.cls);    D.len = single(S.len);
    D.x_mm = int32(round(S.x*1000));  D.y_mm = int32(round(S.y*1000));
    D.t0ms = S.t0ms;  [~,nm,ex] = fileparts(raw{b,2});  D.source = [nm ex]; %#ok<STRNU>
    save(fullfile(outDir,['us101_' raw{b,1} '.mat']),'-struct','D','-v7');
    info.rows(b) = numel(S.veh);  info.vehicles(b) = numel(unique(S.veh));
end
end
