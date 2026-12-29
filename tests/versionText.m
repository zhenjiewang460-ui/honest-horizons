function t = versionText()
if exist('OCTAVE_VERSION','builtin'), t = ['GNU Octave ' version]; else, t = ['MATLAB ' version]; end
end
