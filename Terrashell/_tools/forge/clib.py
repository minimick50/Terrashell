# compiles (once per machine) and loads the small C helpers that bake light into models. Needs gcc or clang
import ctypes,os,subprocess,sys,shutil
D=os.path.dirname(os.path.abspath(__file__))
def load(n):
    c=f'{D}/{n}.c'; so=f'{D}/{n}.so'
    if not os.path.exists(so) or os.path.getmtime(so)<os.path.getmtime(c):
        cc=shutil.which('gcc') or shutil.which('clang')
        if not cc: sys.exit('The model tools need gcc or clang.')
        t=f'{so}.{os.getpid()}'; subprocess.check_call([cc,'-O3','-march=native','-ffast-math','-fopenmp','-shared','-fPIC',c,'-o',t,'-lm']); os.replace(t,so)
    return ctypes.CDLL(so)
