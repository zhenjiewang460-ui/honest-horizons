function [W,info,S,E] = blockWindows(file,cfg,lim,refWin,mode,noiseSig)
%BLOCKWINDOWS  Block file -> causal states -> scene -> forecast windows.
%   MODE 'causal' (default) builds inputs from the causal filter.
%   MODE 'leaky'  builds inputs from the zero-phase smoothed trajectory, the way
%   many published pipelines do. It exists only to measure the damage.
%   MODE 'onesided' fits a parabola to the last REFWIN samples (causal control).
%   NOISESIG adds white position noise [m] to the measurements (not to the targets).
if nargin<4 || isempty(refWin), refWin = cfg.refWin; end
if nargin<5 || isempty(mode), mode = 'causal'; end
if nargin<6, noiseSig = 0; end
S = loadBlock(file);
yref.y = sgSmooth(S.y,S.seg,cfg.refWin);
yref.x = sgSmooth(S.x,S.seg,cfg.refWin);
if noiseSig>0
    hhSeed(cfg.seed+round(1000*noiseSig));
    S.y = S.y+noiseSig*randn(size(S.y)); S.x = S.x+0.3*noiseSig*randn(size(S.x));
end
E = causalStates(S,cfg);
if strcmp(mode,'leaky')
    ys = sgSmooth(S.y,S.seg,refWin); xs = sgSmooth(S.x,S.seg,refWin);
    E.y = ys; E.x = xs;
    E.v = centralDiff(ys,S.seg,cfg.Ts); E.u = centralDiff(xs,S.seg,cfg.Ts);
    E.a = centralDiff(E.v,S.seg,cfg.Ts);
end
if strcmp(mode,'onesided')               % second causal estimator, as a control
    [E.y,E.v,E.a] = oneSidedFit(S.y,S.seg,refWin,cfg.Ts,E);
    [E.x,E.u] = oneSidedFit(S.x,S.seg,refWin,cfg.Ts,struct('y',E.x,'v',E.u,'a',0*E.x));
end
L = sceneGraph(S,E,cfg);
W = makeWindows(S,E,L,yref,cfg,lim);
info.nVeh = numel(unique(W.veh)); info.nWin = numel(W.veh);
info.eligible = W.nEligible; info.lost = W.nLost; info.t0ms = S.t0ms;
info.lastEntry = S.t(find(S.veh==max(S.veh),1));
info.meanSpeed = mean(W.v0);
end
