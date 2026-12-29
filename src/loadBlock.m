function S = loadBlock(file)
%LOADBLOCK  Read a compact block written by CONVERTBLOCKS into SI doubles.
D = load(file);
S.veh = double(D.veh); S.frame = double(D.frame); S.lane = double(D.lane);
S.cls = double(D.cls); S.len = double(D.len);
S.x = double(D.x_mm)/1000; S.y = double(D.y_mm)/1000;
S.t = S.frame/10; S.t0ms = D.t0ms; S.source = D.source;
S.seg = cumsum([true; diff(S.veh)~=0 | diff(S.frame)~=1]);
end
