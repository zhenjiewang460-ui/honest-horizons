function d = checkToolboxTwin()
%CHECKTOOLBOXTWIN  Copy the trained weights into a dlnetwork and compare outputs.
%   Weight rows are ordered reset, update, candidate; the reset gate acts after the
%   multiplication. The meaning of the update gate z is not the same everywhere:
%     this project   h = (1-z).*h_old + z.*candidate
%     other sources  h = z.*h_old + (1-z).*candidate
%   Both describe the same family of networks, because sigmoid(-a) = 1-sigmoid(a):
%   changing the sign of all update-gate weights turns one into the other. The check
%   therefore tries both mappings, reports which one the toolbox uses, and needs exactly
%   one of them to agree to single precision.
%   STATUS: not yet executed, see docs/ACCEPTANCE_TESTS.md, item T4.
root = projectRoot(); T = load(fullfile(root,'models','hh_predictor.mat')); P = T.P;
nH = size(P.R,2); nF = size(P.W,2); nS = size(P.D,2)-nH;
net = dlnetwork;
net = addLayers(net,[sequenceInputLayer(nF,'Name','seq'); gruLayer(nH,'OutputMode','last','Name','gru'); concatenationLayer(1,2,'Name','cat')
    fullyConnectedLayer(size(P.D,1),'Name','fc1'); tanhLayer('Name','tanh'); fullyConnectedLayer(size(P.O,1),'Name','out')]);
net = addLayers(net,featureInputLayer(nS,'Name','static'));
net = connectLayers(net,'static','cat/in2');
rng(1); X = randn(nF,7,16,'single'); S = randn(nS,7,'single');
net = initialize(net,dlarray(X,'CBT'),dlarray(S,'CB'));
net = put(net,'fc1','Weights',P.D); net = put(net,'fc1','Bias',P.d);
net = put(net,'out','Weights',P.O); net = put(net,'out','Bias',P.o);
N = struct('W',P.W,'R',P.R,'b',P.b,'D',P.D,'d',P.d,'O',P.O,'o',P.o);
f = fieldnames(N); for i = 1:numel(f), N.(f{i}) = single(N.(f{i})); end
Y1 = gruForward(N,X,S); u = nH+1:2*nH; e = zeros(1,2); txt = {'same update gate','complementary update gate (signs changed)'};
for k = 1:2
    W = P.W; Rr = P.R; b = P.b; if k==2, W(u,:) = -W(u,:); Rr(u,:) = -Rr(u,:); b(u) = -b(u); end
    net = put(net,'gru','InputWeights',W); net = put(net,'gru','RecurrentWeights',Rr); net = put(net,'gru','Bias',b);
    Y2 = extractdata(predict(net,dlarray(X,'CBT'),dlarray(S,'CB'))); e(k) = max(abs(Y1(:)-Y2(:)));
    fprintf('hand-written GRU vs dlnetwork, %-42s max |difference| = %.2e\n',[txt{k} ':'],e(k));
end
d = min(e); assert(sum(e<1e-4)==1,'Expected exactly one matching convention.');
fprintf('gruLayer uses the %s\n',txt{find(e<1e-4)}); %#ok<FNDSB>
end

function net = put(net,layer,par,val)
L = net.Learnables; i = strcmp(string(L.Layer),layer) & strcmp(string(L.Parameter),par);
assert(nnz(i)==1); net.Learnables.Value{i} = dlarray(single(val));
end
