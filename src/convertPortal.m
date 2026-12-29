function info = convertPortal(file,outDir,cfg)
%CONVERTPORTAL  I-80 rows of the ITS DataHub table -> compact blocks I1, I2, I3.
%   FILE is written by tools/download_i80.sh: comma separated, one header line,
%   columns vehicle_id, frame_id, total_frames, global_time, local_x, local_y,
%   v_length, v_class, lane_id. The table holds three recordings whose vehicle
%   numbers restart. global_time - 100*frame_id is constant within a recording and
%   separates them. Local_X/Local_Y are the original, unsmoothed values.
M = dlmread(file,',',1,0); %#ok<DLMRD>
k = M(:,4)-100*M(:,2); u = unique(k); assert(numel(u)==3,'expected three recordings');
for i = 1:3
    Q = sortrows(M(k==u(i),:),[1 2]); t0 = floor(min(Q(:,4))/1000)*1000;
    D = struct('veh',uint16(Q(:,1)),'frame',uint32(round((Q(:,4)-t0)/100)),'lane',uint8(Q(:,9)),'cls',uint8(Q(:,8)), ...
        'len',single(Q(:,7)*cfg.ft2m),'x_mm',int32(round(Q(:,5)*cfg.ft2m*1000)),'y_mm',int32(round(Q(:,6)*cfg.ft2m*1000)),'t0ms',t0, ...
        'source','ITS DataHub 8ect-6jqj, location i-80'); %#ok<NASGU>
    save(fullfile(outDir,sprintf('i80_I%d.mat',i)),'-struct','D','-v7');
    info.rows(i) = size(Q,1); info.vehicles(i) = numel(unique(Q(:,1))); info.t0ms(i) = t0;
end
end
