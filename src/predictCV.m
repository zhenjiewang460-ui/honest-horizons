function P = predictCV(W,cfg)
%PREDICTCV  Constant velocity from the causal state.
P = W.v0*cfg.h;
end
