function r = projectRoot()
%PROJECTROOT  Absolute path of the repository, independent of the current folder.
r = fileparts(fileparts(mfilename('fullpath')));
end
