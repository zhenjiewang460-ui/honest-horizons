function t = allFinite(R)
%ALLFINITE  True if every field of R contains finite numbers only.
f = fieldnames(R); t = true; for i = 1:numel(f), t = t && all(isfinite(R.(f{i})(:))); end
end
