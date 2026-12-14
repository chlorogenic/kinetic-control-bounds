"""Instantaneous washout, normalized pool 1, one or more initially empty filters."""
from scipy.linalg import expm
from scipy.optimize import brentq
import numpy as np
def profile(k,d,filters):
    rates=np.array([k,d,*filters])
    A=-np.diag(rates)
    A[1,0]=k
    for j in range(2,len(rates)):
        A[j,j-1]=rates[j]
    return A
def peak(A):
    def slope(t):
        return A[-1] @ expm(A*t)[:,0]
    t=brentq(slope,0.01/max(-np.diag(A)),10/min(-np.diag(A)))
    return t,expm(A*t)[-1,0]
for k,z in [(2,.4),(.4,2),(.4,.4),(2,2),(2,.1),(.4,4)]:
    print('k_off = %4g, k_z = %4g, t* = %.6f, z* = %.6f'%(k,z,*peak(profile(k,1,[z]))))
count=0
error=0.
for d in [.5,1,2.0]:
    for filters in [[.4],[2.],[1,1],[.1,2.,5.]]:
        rates=[.1,.4,.5,1.,2.,4.,8.]
        for b,a in zip(rates,rates[1:]):
            fast=profile(a,d,filters)
            slow=profile(b,d,filters)
            ta,pa=peak(fast)
            tb,pb=peak(slow)
            assert ta<tb and pa>pb
            augmented=profile(a,d,[*filters,b])
            for t in (ta/2,ta,tb,2*tb):
                y=expm(augmented*t)[:,0]
                error=max(error,abs(expm(slow*t)[-1,0]-(b/a*y[-2]+(1-b/a)*y[-1])))
            count+=1
assert error<1e-10
print('pairs with shared cascade', count,'maximum mixture discrepancy',error)
