import numpy as np,cv2
rng=np.random.default_rng(3); N=1024
def noise(f,s):
    r=np.random.default_rng(s); F=np.fft.fft2(r.standard_normal((N,N))); k=np.hypot(*np.meshgrid(np.fft.fftfreq(N)*N,np.fft.fftfreq(N)*N)); v=np.fft.ifft2(F*(k+1)**-f*(k>0)).real; v-=v.min(); return v/v.max()
g=noise(1.5,1)*.6+noise(1.0,2)*.4; g=(g-g.mean())/g.std()
st=cv2.blur(np.random.default_rng(5).random((N,N)).astype(np.float32),(3,61),borderType=cv2.BORDER_WRAP if 0 else cv2.BORDER_REFLECT); st=(st-st.mean())/st.std()
scr=np.zeros((N,N),np.float32)
for _ in range(240):
    x,y=rng.integers(0,N,2); a=rng.uniform(0,6.28); l=rng.uniform(10,90); cv2.line(scr,(int(x),int(y)),(int(x+np.cos(a)*l),int(y+np.sin(a)*l)),float(rng.uniform(.2,.8)),1,cv2.LINE_AA)
h=np.ones((N,N),np.float32); tone=np.zeros((N,N),np.float32)
def split(x,y,w,hh,d):
    if d==0 or (w<=128 and hh<=128) or (rng.random()<.2 and max(w,hh)<=256):
        tone[y:y+hh,x:x+w]=rng.uniform(-1,1)
        cv2.rectangle(h,(x,y),(x+w-1,y+hh-1),0.,2)
        if rng.random()<.35 and min(w,hh)>=96: cv2.rectangle(h,(x+14,y+14),(x+w-15,y+hh-15),.45,2)
        for a in range(x+9,x+w-6,max(16,(w-18)//max(1,w//40))):
            for b in (y+8,y+hh-9): cv2.circle(h,(a,b),2,1.8,-1,cv2.LINE_AA)
        for b in range(y+9,y+hh-6,max(16,(hh-18)//max(1,hh//40))):
            for a in (x+8,x+w-9): cv2.circle(h,(a,b),2,1.8,-1,cv2.LINE_AA)
        if rng.random()<.14 and min(w,hh)>=96:
            for b in range(y+hh//3,y+2*hh//3,9): cv2.line(h,(x+w//4,b),(x+3*w//4,b),.1,3)
        return
    if w>=hh: c=w//2; split(x,y,c,hh,d-1); split(x+c,y,w-c,hh,d-1)
    else: c=hh//2; split(x,y,w,c,d-1); split(x,y+c,w,hh-c,d-1)
split(0,0,N,N,8); h=cv2.GaussianBlur(h,(0,0),.9)
gx=np.roll(h,-1,1)-np.roll(h,1,1); gy=np.roll(h,-1,0)-np.roll(h,1,0)
u=lambda a:np.clip(a*255,0,255).astype(np.uint8)
# B,G,R,A = grunge, normal y, normal x, height/tone
cv2.imwrite(__import__('os').path.join(__import__('os').path.dirname(__import__('os').path.abspath(__file__)),'../../tex/plate.png'),cv2.merge([u(.5+g*.14+st*.05+scr*.35),u(.5-gy*.5),u(.5-gx*.5),u(np.clip(h,0,1)*.6+.2+tone*.16)]))
# tex/icon.png was cropped from a picture that isn't in this repository, so it isn't made here
