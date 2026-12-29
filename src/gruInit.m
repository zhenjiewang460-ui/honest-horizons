function N = gruInit(nF,nS,nH,nD,nO)
%GRUINIT  Parameters of a one-layer GRU encoder with a dense decoder.
%   nF sequence features, nS static features, nH GRU units, nD dense units,
%   nO outputs. Weight layout follows Deep Learning Toolbox gruLayer (reset gate
%   applied after multiplication; rows ordered reset, update, candidate), so the
%   weights can be copied into a toolbox network, see simulink/../dlt.
u = @(r,c) single((2*rand(r,c)-1)*sqrt(6/(r+c)));     % Glorot uniform
N.W = [u(nH,nF);u(nH,nF);u(nH,nF)];                   % 3nH x nF
R = zeros(3*nH,nH,'single');
for g = 0:2, [q,~] = qr(randn(nH)); R(g*nH+(1:nH),:) = single(q); end
N.R = R;
N.b = zeros(3*nH,1,'single');
N.D = u(nD,nH+nS);  N.d = zeros(nD,1,'single');
N.O = u(nO,nD)*0.1; N.o = zeros(nO,1,'single');
end
