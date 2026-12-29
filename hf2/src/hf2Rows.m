function I = hf2Rows(g,blocks,keep)
%HF2ROWS  Rows of the controllers 1, 2, 3 behind the same cars, one column each, same order.
if nargin<3, keep = true(size(g,1),1); end
for k = 1:3, q = find(ismember(g(:,1),blocks) & g(:,2)==k & keep(:)); [~,s] = sortrows(g(q,[1 3])); I(:,k) = q(s); end %#ok<AGROW>
assert(isequal(g(I(:,1),[1 3]),g(I(:,2),[1 3]),g(I(:,3),[1 3])));
end
