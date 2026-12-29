function cfg = hhConfig()
%HHCONFIG  Single source of truth for every constant used in the project.
%   CFG = HHCONFIG() returns a struct. Nothing else in the code base hard-codes
%   a time constant, a split boundary or a tuning grid.

cfg.version   = '2.1.0';
cfg.ft2m      = 0.3048;

% ---- timing ---------------------------------------------------------------
cfg.Ts        = 0.1;            % s, native NGSIM frame period
cfg.dec       = 2;              % history/horizon are sampled at 5 Hz
cfg.histSec   = 3;              % s of history (same as Deo & Trivedi 2018)
cfg.horSec    = 5;              % s of forecast horizon
cfg.nHist     = 16;             % samples: t0-3.0 ... t0  (5 Hz)
cfg.nHor      = 25;             % samples: t0+0.2 ... t0+5.0
cfg.h         = (1:cfg.nHor)*cfg.Ts*cfg.dec;   % horizon axis [s]
cfg.strideSec = 1;              % s between forecast origins of one vehicle
cfg.warmSec   = 4;              % s of filter warm-up before a window may start

% ---- scene ----------------------------------------------------------------
cfg.K         = 4;              % number of leaders that are looked at
cfg.nLeadHist = 26;             % leader history samples, t0-5.0 ... t0 (5 Hz)
cfg.maxGap    = 120;            % m, bumper gap beyond which "no leader"
cfg.sectionEnd= 640;            % m, downstream end of the studied section
cfg.endMargin = 15;             % m, eligibility margin (uses present state only)
cfg.nThrough  = 5;              % through lanes 1..5; the rest are aux/ramps

% ---- causal Kalman filter (constant acceleration), tuned on block A only ---
cfg.kf.sigJerk = 6.0;           % m/s^3 / sqrt(Hz)   process noise
cfg.kf.sigPos  = 0.20;          % m                  measurement noise
cfg.kf.sigLatA = 0.6;           % m/s^2 / sqrt(Hz)
cfg.kf.sigLat  = 0.20;          % m

% ---- reference (target) trajectory: zero-phase, used for TARGETS only ------
cfg.refWin    = 11;             % samples (1.1 s) quadratic Savitzky-Golay

% ---- embargo --------------------------------------------------------------
cfg.embargoSec= 60;             % s removed at each contiguous file boundary

% ---- uncertainty ----------------------------------------------------------
cfg.alpha     = 0.10;           % 1 - nominal coverage
cfg.aciGamma  = 0.02;           % adaptive-conformal step size

% ---- reproducibility ------------------------------------------------------
cfg.seed      = 20270305;
end
