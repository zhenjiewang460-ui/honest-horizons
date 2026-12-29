function hf2_verdicts(O,W,N)
%HF2_VERDICTS  The expectations of docs/PROTOCOL_HF2.md against the results.
%   O, W, N: outputs of HF2_RIDE, HF2_WARNING, HF2_NEED. The expectations were worded by the AI.
%   A refuted one says nothing against the author's concepts, which are about people.
c = hf2Candidates(); d = O.d; w = {'refuted','holds'}; f = fopen(fullfile(projectRoot(),'hf2','results','verdicts.csv'),'w'); fprintf(f,'expectation,verdict,evidence\n');
v = squeeze(d(2:3,2,3,:)); fprintf(f,'HA1,%s,"context S at a jolt, preview minus reactive: US-101 %+.3f [%.3f, %.3f], I-80 %+.3f [%.3f, %.3f]"\n',w{1+all(v(:,2)>0)},v');
v = O.turn(2:3,2); t = {'none','none'}; for i = 1:2, if ~isnan(v(i)), t{i} = sprintf('%.2f',v(i)); end, end
fprintf(f,'HA2,%s,"factor g at which the ranking by A turns: US-101 %s, I-80 %s"\n',w{1+all(isnan(v))},t{:});
v = max(abs(O.novA(:,1:12)),[],2); fprintf(f,'HA3,%s,"largest rank correlation of the context part with a measure of V2.4-HF: reactive %.2f, preview %.2f"\n',w{1+all(v<0.9)},v);
v = squeeze(d(2,2,4,:)); t = w{1+(v(2)>0)}; if any(O.two(2,1:2)<c.minRuns), t = 'not assessable'; end
fprintf(f,'HB1,%s,"B per minute on US-101, preview minus reactive %+.3f [%.3f, %.3f]; runs with two jolts or more: %d and %d of 120"\n',t,v,O.two(2,1:2));
fprintf(f,'HB2,%s,"rank correlation of B with jolts per minute: reactive %.2f, preview %.2f"\n',w{1+all(O.novB(:,10)<0.9)},O.novB(:,10));
a = {'reactive','preview'}; for k = 1:2, v = squeeze(W.r(2,k,5,:)); fprintf(f,'HW1 %s,%s,"GRU, 3 to 5 s ahead: recall %.2f, precision %.2f, recall by chance %.2f"\n',a{k},w{1+all(v(1:2)>=0.5)},v(1:3)); end
v = squeeze(N(2,1,3,:)); fprintf(f,'HW2,%s,"half of the forecast error left, reactive, 3 to 5 s: recall %.2f, precision %.2f"\n',w{1+all(v>=0.5)},v); fclose(f);
type(fullfile(projectRoot(),'hf2','results','verdicts.csv'));
end
