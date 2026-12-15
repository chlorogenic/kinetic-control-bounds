"""Cross-check the published page with the repository API. Run without -O."""
import csv, json, subprocess, sys
from pathlib import Path
from fractions import Fraction as F
import numpy as np
if not __debug__: raise RuntimeError('Run without -O')
repo,html = map(lambda arg:Path(arg).resolve(),sys.argv[1:3])
sys.path.insert(0,str(repo))
import kinetic_bounds as kb
page=json.loads(subprocess.check_output(['node',str(Path(__file__).with_name('read_page.cjs')),str(html)]))
assert len(page['profiles'])==121
assert np.allclose([row['a'] for row in page['profiles']], 2.**np.linspace(-3,3,121),atol=1e-14,rtol=0)
err_ode=err_svg=err_formula=err_dots=err_label=0
for row in page['profiles']:
    a=row['a']
    static=kb.static_dimer_peak(a)
    err_formula=max(err_formula,abs(row["ss"]-static),abs(row['st']-static),abs(row['r']-2/a))
    peaks=[static]
    for j,(ron,roff) in enumerate([(1.,1./a),(a,1.)]):
        sol=kb.solve_cooperative_dimer_ode(k_on1=1.,k_off1=1.,rho_on=ron,rho_off=roff,t_end=6.,n_pts=601)
        peak=kb.washout_peak(2*roff)
        tp=kb.washout_peak_time(2*roff,1.)
        peaks.append(peak)
        if j==0:
            err_formula=max(err_formula,abs(peak-row['peak']),abs(tp-row['tp']))
        err_formula=max(err_formula,np.max(abs(np.array(row['exact'][j])-[tp,peak])))
        err_dots=max(err_dots,np.max(abs(np.array(row['dots'][j])-[tp,peak])))
        for field in ['arrays','svg']:
            err=np.max(abs(np.array(row[field][j])-sol['D1']))
            if field=='arrays':err_ode=max(err_ode,err)
            else:err_svg=max(err_svg,err)
    err_label=max(err_label,np.max(abs(np.array(row['labels'])-peaks)))
    assert np.sign(1-a)==np.sign(row['peak']-row['ss'])==np.sign(row['ss']-.5)
assert err_formula<1e-12 and err_label<=5.001e-4 and err_dots<1e-6
assert err_ode<1e-7 and err_svg<2.8e-6
print('121 alpha × 2 trajectories × 601 times = 145442')
for label,err in [('closed forms & SVG marker attributes',err_formula),('unrounded JS vs Python BDF',err_ode),('rendered path data vs BDF',err_svg),('legend rounding',err_label),('marker DOM float coordinates',err_dots)]:
    print('max abs error',label,format(err,'.6g'))
for lang,rows in page['ranges'].items():
    assert len(rows)==46*6
    counts={}
    for n,row in enumerate(rows):
        i=5+n%46
        h=F(1+n//46,10)
        assert row["h"]==h*100
        q=F(i,100)
        lo,hi=50*q*(1-h),50*q*(1+h)
        direction='reverse' if hi<8 else 'same' if lo>12 else 'overlap'
        assert row['q']==float(q) and row['interval']==[float(lo),float(hi)] and row['order']==direction
        assert abs(row['left']-100*float(lo)/40)<1e-4 and abs(row['width']-100*float(hi-lo)/40)<1e-4
        counts[direction]=counts.get(direction,0)+1
    print(lang,counts)
with (repo/'prl2_kinetic_bridge/results/karoulia_dual_readout_audit.tsv').open() as fo:
    expected=[]
    for row in csv.DictReader(fo,delimiter='\t'):
        a,b=[row['c_cross_'+k+'_uM'] for k in ('pMEK','pERK')]
        if a and b:expected.append([row['drug'],a,b,f'{max(float(a)/float(b),float(b)/float(a)):.2f}×'])
assert len(expected)==4 and page['raf']==expected
print('RAF pairs',expected)

# Bracketing concentrations in μM from the SK-MEL-2 data, also in Supplement S5.
assert page['brackets']==[['0.3–1','0.3–1'],['1–3','1–3'],['0.1–0.3','0.3–1'],['1–3','1–3']]

# TAK intensities at vehicle, 1 and 3 μM in Fit_Karoulia_UnifiedModel.ipynb
# https://github.com/GMendiratta/RAF-PA/tree/main/Numerical_RAF_PA_Mechanisms
def tak_crossing(channel):
    total_mek = (27, 31, 32)
    baseline, left, right = (F(y, total) for y, total in zip(channel, total_mek))
    assert left > baseline > right
    weight = (left - baseline) / (left - right)
    return 3 ** float(weight), 1 + 2 * weight

log_m, lin_m = tak_crossing((22, 41, 25))
log_e, lin_e = tak_crossing((90, 110, 58))
assert [f'{x:.4f}' for x in (log_m, log_e)] == page['raf'][1][1:3]
assert f'{log_m/log_e:.2f}' == '2.45'
assert f'{float(lin_m/lin_e):.2f}' == '2.30'
print('All checks passed')
