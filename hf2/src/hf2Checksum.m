function s = hf2Checksum(f)
%HF2CHECKSUM  [bytes checksum] of a file, the same in MATLAB and Octave without any toolbox.
h = fopen(f,'r'); assert(h>0,'missing file: %s',f); x = fread(h,inf,'uint8=>double'); fclose(h);
s = [numel(x) mod(sum(mod((1:numel(x))',65521).*x),4294967291)];
end
