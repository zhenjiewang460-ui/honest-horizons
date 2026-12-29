function U = matchWindows(U,V)
%MATCHWINDOWS  Rows of U that describe the same vehicle and origin as rows of V.
key = @(w) w.veh*1e6+round(w.t0*10); [~,i] = intersect(key(U),key(V)); U = subWindows(U,i);
end
