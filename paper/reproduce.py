"""Run the public SciPy calls, then trace the tail sets and nuisance searches."""
from fractions import Fraction as Q
import sys
from unittest.mock import patch
import numpy as np
import scipy
from scipy import stats
from scipy.stats import _hypotests as hyp
from verify import mask, null_mass, WITNESSES

def audit(m,n,events,alpha,q):
    print(f"sample sizes = {m}, {n}    null rate = {q}    alpha = {alpha}")
    raw=hyp.shgo
    reject=[]
    for i,j in events:
        t=[[i,j],[m-i,n-j]]
        out=stats.barnard_exact(t)
        trace=[]
        def checked(f,*args,**kw):
            # The third argument in the 1.17.0 implementation is the mask.
            assert np.array_equal(kw['args'][2],mask(m,n,i,j))
            def record(x,*args):
                trace.append(float(np.ravel(x)[0]))
                return f(x,*args)
            return raw(record,*args,**kw)
        with patch.object(hyp,"shgo",checked):
            repeated=stats.barnard_exact(t)
        assert trace and abs(repeated.pvalue-out.pvalue)<1e-12
        pos=[min(x,1-x) for x in trace if 0<x<1]
        print(t, "default",float(out.pvalue),"exact mask confirmed,",
              "closest interior evaluation to an endpoint",min(pos),flush=True)
        if out.pvalue<=alpha:
            reject.append((i,j))
    print("Rejected outcomes in list",reject)
    mass=null_mass(m,n,q,reject)
    print("Exact lower bound on size, printed as a decimal",float(mass))
    return mass

if __name__=="__main__":
    print("Python",sys.version,"NumPy",np.__version__,"SciPy",scipy.__version__)
    print("Default public function",stats.barnard_exact([[1,0],[49,200]]))
    print("64 points",stats.barnard_exact([[1,0],[49,200]],n=64))
    t=[[13,0],[29,42]]
    print(t,stats.fisher_exact(t),stats.barnard_exact(t))
    # A software check of the entire edge used in the small power proof.
    # Keep these public calls independent of the later optimizer tracing.
    for name,func in [("Fisher",stats.fisher_exact),("Barnard",stats.barnard_exact)]:
        rejected=[i for i in range(43) if func([[i,0],[42-i,42]]).pvalue <= 1e-4]
        print(name,"edge rejections at 0.0001 for Y=0",rejected)
    a=audit(50,200,WITNESSES,.05,Q(1,175))
    b=audit(133,891,[(1,0),(2,0),(3,0),(3,1),(3,2)],.01,Q(1,1024))
    if a<Q(9183,100000) or b<Q(5,100):
        print("At least one software result differs from the audited build.")
