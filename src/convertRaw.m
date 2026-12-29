function n = convertRaw(file,outName,outDir,cfg)
%CONVERTRAW  One ORIGINAL NGSIM file (.txt or .csv, 18 columns) -> compact block.
%   Uses Local_X/Local_Y directly, so the file must not have been smoothed.
%   OUTNAME e.g. 'i80_I1'. Returns [rows vehicles].
S = prepareNgsim(file,cfg);
D.veh = uint16(S.veh); D.frame = uint32(S.frame); D.lane = uint8(S.lane); D.cls = uint8(S.cls);
D.len = single(S.len); D.x_mm = int32(round(S.x*1000)); D.y_mm = int32(round(S.y*1000));
D.t0ms = S.t0ms; [~,nm,ex] = fileparts(file); D.source = [nm ex]; %#ok<STRNU>
save(fullfile(outDir,[outName '.mat']),'-struct','D','-v7');
n = [numel(S.veh) numel(unique(S.veh))];
end
