function hhSeed(s)
%HHSEED  Seed the uniform and normal generators in MATLAB and in GNU Octave.
%   The two programs use different generators, so results that depend on random
%   numbers agree statistically, not bit for bit, between them.
if exist('OCTAVE_VERSION','builtin')
    rand('twister',s);  randn('twister',s+1);  randperm(3); %#ok<RAND>
else
    rng(s,'twister');
end
end
