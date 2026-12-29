function o = gruOptions(seed)
%GRUOPTIONS  Fixed training options (chosen on development block B, then frozen).
o = struct('nH',48,'nD',64,'batch',256,'epochs',12,'lr',2e-3,'wd',1e-5,'seed',seed,'verbose',false);
end
