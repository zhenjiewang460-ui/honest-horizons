#!/usr/bin/env python3
"""Build apply_v2_1_patch.m: one file that turns an unpacked V2 into V2.1 (Simulink part).
Usage: make_patch.py V2_FOLDER OUT_FOLDER. Every new file is embedded as comment lines '%:...'."""
import os, sys
NEW = ['simulink/build_hh_model.m', 'simulink/portSizes.m', 'simulink/setPortSizes.m', 'simulink/precheck_simulink.m']
SAME = ['tum_acceptance.m'] + ['simulink/%s.m' % f for f in ('run_simulink', 'compareLoop', 'simulateReference', 'scenarioSignals', 'accParameters', 'guardLevel',
        'setMatlabFunctionCode', 'fillModelWorkspace', 'hhStepEstimator', 'hhStepFeatures', 'hhStepPredictor', 'hhStepConformal', 'hhStepController')] + ['models/hh_predictor.mat']
here, v2, out = os.path.dirname(os.path.dirname(os.path.abspath(__file__))), sys.argv[1], sys.argv[2]

def rd(root, f): return open(os.path.join(root, f), 'rb').read()
def fp(b, text=True):
    h = 0
    for c in (b.replace(b'\r', b'') if text else b): h = (h*31+c) % 4294967296
    return h
def row(f, *v): return "'%s',%s" % (f, ','.join('%d' % x for x in v))
old = lambda f: fp(rd(v2, f)) if os.path.exists(os.path.join(v2, f)) else -1
for f in SAME: assert rd(v2, f) == rd(here, f), f + ' differs between V2 and V2.1'
for f in NEW: rd(here, f).decode('ascii')
T = open(os.path.join(here, 'tools', 'patch_template.txt')).read()
T = T.replace('@NEW@', '\n     '.join(row(f, old(f), fp(rd(here, f))) for f in NEW)).replace('@SAME@', '\n     '.join(row(f, fp(rd(v2, f), f.endswith('.m'))) for f in SAME))
for f in NEW: T += '%%<<< %s\n' % f + ''.join('%:' + l + '\n' for l in rd(here, f).decode().rstrip('\n').split('\n')) + '%>>>\n'
os.makedirs(out, exist_ok=True); open(os.path.join(out, 'apply_v2_1_patch.m'), 'w').write(T)
for f in NEW:
    p = os.path.join(out, 'honest-horizons-v2', f); os.makedirs(os.path.dirname(p), exist_ok=True); open(p, 'wb').write(rd(here, f))
print('patch written,', len(T), 'characters')
