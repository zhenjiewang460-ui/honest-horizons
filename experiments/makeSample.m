function makeSample(name,lim)
%MAKESAMPLE  Cut a short excerpt of a block for data/sample (quick demo, tests).
root = projectRoot(); D = load(fullfile(root,'data','processed',['us101_' name '.mat']));
k = double(D.frame)/10>=lim(1) & double(D.frame)/10<=lim(2);
f = {'veh','frame','lane','cls','len','x_mm','y_mm'}; for i = 1:numel(f), D.(f{i}) = D.(f{i})(k); end
D.source = sprintf('%s, block %s, %g-%g s',D.source,name,lim); %#ok<STRNU>
save(fullfile(root,'data','sample','us101_sample.mat'),'-struct','D','-v7');
end
