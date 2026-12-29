function G = kfGains(T,q,r,n,order)
%KFGAINS  Pre-computed Kalman gains for a constant-acceleration (order 3) or
%   constant-velocity (order 2) model with position measurements.
%   The model is time invariant and every vehicle starts from the same prior, so
%   the gain depends only on the number of samples since birth. That lets the
%   batch filter run over all vehicles at once. KFSTEP is the recursive twin
%   used inside Simulink; tests/run_tests.m checks that both agree.
if order==3
    A = [1 T T^2/2; 0 1 T; 0 0 1];
    b = [T^3/6; T^2/2; T];
    P = diag([r^2 15^2 1.5^2]);
else
    A = [1 T; 0 1];
    b = [T^2/2; T];
    P = diag([r^2 0.5^2]);
end
Q = (b*b')*q^2/T;
G = zeros(order,n);
for k = 1:n
    if k>1, P = A*P*A' + Q; end
    s      = P(1,1) + r^2;
    g      = P(:,1)/s;
    G(:,k) = g;
    P      = P - g*P(1,:);
    P      = (P+P')/2;
end
end
