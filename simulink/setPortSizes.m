function n = setPortSizes(b)
%SETPORTSIZES  Declare the size of the array signals of a MATLAB Function block.
%   Uses the table PORTSIZES. Scalars and constants stay inherited: a Constant block sends a
%   scalar as 1-by-1 matrix, a clock as one element, and both are correct.
%   The Signal Specification blocks of the model already fix the same sizes. This is a second
%   safeguard, so a release that refuses the Stateflow interface gives a note, not an error.
%   N is the number of declared ports.
T = portSizes(); t = T(strcmp({T.block},b(find(b=='/',1)+1:end))); n = 0;
assert(isscalar(t),'%s is missing in portSizes.m',b); want = [t.in;t.out]; want = want(cellfun(@(d,s) s && prod(d)>1,want(:,2),want(:,3)),:);
try
    c = find(sfroot,'-isa','Stateflow.EMChart','Path',b); d = find(c,'-isa','Stateflow.Data');
    for i = 1:numel(d)
        k = find(strcmp(want(:,1),d(i).Name),1);
        if ~isempty(k), a = d(i).Props; a = a.Array; a.Size = sprintf('[%d %d]',want{k,2}); n = n+1; end
    end
    if n<size(want,1), fprintf('note: %s, %d of %d sizes declared in the block\n',b,n,size(want,1)); end
catch e
    fprintf('note: %s, sizes not declared in the block (%s). The Signal Specification blocks remain.\n',b,e.message);
end
end
