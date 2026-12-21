// BVH + fixed-direction gather: direct lights with shadows, AO, emissive, one bounce
#include <stdlib.h>
#include <math.h>
#include <string.h>
typedef struct{float a[3],b[3];int l,n;}Nd;
static Nd*nd;static int nn,*ix;static const float*P;static const int*I;static float*cen,*bb;
static void build(int k,int s,int e){Nd*q=&nd[k];for(int a=0;a<3;a++){q->a[a]=1e9;q->b[a]=-1e9;}float ca[3]={1e9,1e9,1e9},cb[3]={-1e9,-1e9,-1e9};
 for(int i=s;i<e;i++){int t=ix[i];for(int a=0;a<3;a++){q->a[a]=fminf(q->a[a],bb[t*6+a]);q->b[a]=fmaxf(q->b[a],bb[t*6+3+a]);ca[a]=fminf(ca[a],cen[t*3+a]);cb[a]=fmaxf(cb[a],cen[t*3+a]);}}
 int ax=0;for(int a=1;a<3;a++)if(cb[a]-ca[a]>cb[ax]-ca[ax])ax=a;float w=cb[ax]-ca[ax];
 if(e-s<=4||w<1e-6){q->l=s;q->n=e-s;return;}
 enum{B=16};int c[B]={0};float ba[B][3],bc[B][3];for(int i=0;i<B;i++)for(int a=0;a<3;a++){ba[i][a]=1e9;bc[i][a]=-1e9;}
#define BIN(t) ({int _b=(int)((cen[(t)*3+ax]-ca[ax])/w*B);_b>=B?B-1:_b;})
 for(int i=s;i<e;i++){int t=ix[i],b=BIN(t);c[b]++;for(int a=0;a<3;a++){ba[b][a]=fminf(ba[b][a],bb[t*6+a]);bc[b][a]=fmaxf(bc[b][a],bb[t*6+3+a]);}}
 float best=1e30;int bs=-1;for(int sp=1;sp<B;sp++){float la[3]={1e9,1e9,1e9},lb[3]={-1e9,-1e9,-1e9},ra[3]={1e9,1e9,1e9},rb[3]={-1e9,-1e9,-1e9};int nl=0,nr=0;
  for(int b=0;b<B;b++){float*x=b<sp?la:ra,*y=b<sp?lb:rb;if(b<sp)nl+=c[b];else nr+=c[b];if(c[b])for(int a=0;a<3;a++){x[a]=fminf(x[a],ba[b][a]);y[a]=fmaxf(y[a],bc[b][a]);}}
  if(!nl||!nr)continue;float A=(lb[0]-la[0])*(lb[1]-la[1])+(lb[1]-la[1])*(lb[2]-la[2])+(lb[2]-la[2])*(lb[0]-la[0]),C=(rb[0]-ra[0])*(rb[1]-ra[1])+(rb[1]-ra[1])*(rb[2]-ra[2])+(rb[2]-ra[2])*(rb[0]-ra[0]);
  float k2=A*nl+C*nr;if(k2<best){best=k2;bs=sp;}}
 int i=s,j=e-1;while(i<=j){int t=ix[i];if(BIN(t)<bs)i++;else{ix[i]=ix[j];ix[j]=t;j--;}}
 int l=nn;nn+=2;q->l=l;q->n=0;build(l,s,i);build(l+1,i,e);}
static int CB=1;
static int hit(const float*o,const float*d,float tm,int any,float*T,float*U,float*V){float iv[3]={1/(d[0]==0?1e-9f:d[0]),1/(d[1]==0?1e-9f:d[1]),1/(d[2]==0?1e-9f:d[2])};int st[64],sp=0,h=-1;st[sp++]=0;
 while(sp){Nd*q=&nd[st[--sp]];float t0=0,t1=tm;for(int a=0;a<3;a++){float x=(q->a[a]-o[a])*iv[a],y=(q->b[a]-o[a])*iv[a];t0=fmaxf(t0,fminf(x,y));t1=fminf(t1,fmaxf(x,y));}if(t0>t1)continue;
  if(q->n){for(int i=q->l;i<q->l+q->n;i++){int t=ix[i];const float*A=P+3*I[t*3],*B=P+3*I[t*3+1],*C=P+3*I[t*3+2];float e[3],f[3],s[3];for(int a=0;a<3;a++){e[a]=B[a]-A[a];f[a]=C[a]-A[a];s[a]=o[a]-A[a];}
    float p[3]={d[1]*f[2]-d[2]*f[1],d[2]*f[0]-d[0]*f[2],d[0]*f[1]-d[1]*f[0]};float dt=e[0]*p[0]+e[1]*p[1]+e[2]*p[2];if(fabsf(dt)<1e-10f||(CB&&dt<0))continue;float id=1/dt;float u=(s[0]*p[0]+s[1]*p[1]+s[2]*p[2])*id;if(u<0||u>1)continue;
    float r[3]={s[1]*e[2]-s[2]*e[1],s[2]*e[0]-s[0]*e[2],s[0]*e[1]-s[1]*e[0]};float v=(d[0]*r[0]+d[1]*r[1]+d[2]*r[2])*id;if(v<0||u+v>1)continue;float t2=(f[0]*r[0]+f[1]*r[1]+f[2]*r[2])*id;
    if(t2>1e-4f&&t2<tm){tm=t2;h=t;*T=t2;*U=u;*V=v;if(any)return h;}}}
  else{int l=q->l;int nr=d[0]+d[1]+d[2]>0;st[sp++]=l+nr;st[sp++]=l+1-nr;}}return h;}
static void env(const float*d,const float*ek,float*c){float k=fmaxf(0,d[0]*ek[0]+d[1]*ek[1]+d[2]*ek[2]);k=k*k*k*k;float u=d[1]*.5f+.5f;for(int a=0;a<3;a++)c[a]=ek[3+a]*k+ek[6+a]*u+ek[9+a]*(1-u);}
void bake(const float*p,const float*N,const float*C,const float*E,int nv,const int*tri,int nt,const float*L,int nl,const float*ek,const float*dirs,int nd_,float emk,float bounce,float*out){
 P=p;I=tri;nd=malloc(sizeof(Nd)*(nt*2+2));nn=1;ix=malloc(4*nt);cen=malloc(12*nt);bb=malloc(24*nt);
 for(int t=0;t<nt;t++){ix[t]=t;for(int a=0;a<3;a++){float x=p[3*tri[t*3]+a],y=p[3*tri[t*3+1]+a],z=p[3*tri[t*3+2]+a];bb[t*6+a]=fminf(x,fminf(y,z));bb[t*6+3+a]=fmaxf(x,fmaxf(y,z));cen[t*3+a]=(x+y+z)/3;}}
 build(0,0,nt);float*D=calloc(nv,12);
 #pragma omp parallel for schedule(dynamic,512)
 for(int i=0;i<nv;i++){const float*n=N+3*i;float o[3];for(int a=0;a<3;a++)o[a]=p[3*i+a]+n[a]*.012f;
  for(int l=0;l<nl;l++){float d[3],r2=0;for(int a=0;a<3;a++){d[a]=L[l*6+a]-o[a];r2+=d[a]*d[a];}if(r2>60)continue;float r=sqrtf(r2);float c=(n[0]*d[0]+n[1]*d[1]+n[2]*d[2])/r;if(c<=0)continue;
   float pw=c/(r2+.25f);float mx=fmaxf(L[l*6+3],fmaxf(L[l*6+4],L[l*6+5]));if(pw*mx<.006f)continue;for(int a=0;a<3;a++)d[a]/=r;float T,U,V;if(hit(o,d,r-.14f,1,&T,&U,&V)>=0)continue;for(int a=0;a<3;a++)D[3*i+a]+=L[l*6+3+a]*pw;}}
 #pragma omp parallel for schedule(dynamic,256)
 for(int i=0;i<nv;i++){const float*n=N+3*i;float o[3];for(int a=0;a<3;a++)o[a]=p[3*i+a]+n[a]*.012f;float s=n[2]>=0?1:-1,a_=-1/(s+n[2]),b=n[0]*n[1]*a_;float u[3]={1+s*n[0]*n[0]*a_,s*b,-s*n[0]},v[3]={b,s+n[1]*n[1]*a_,-n[1]};float g[3]={0,0,0};int bk=0;
  for(int k=0;k<nd_;k++){const float*q=dirs+3*k;float d[3];for(int a=0;a<3;a++)d[a]=u[a]*q[0]+v[a]*q[1]+n[a]*q[2];float T,U,V;int t=hit(o,d,1e6f,0,&T,&U,&V);float c[3];
   if(t<0){env(d,ek,c);for(int a=0;a<3;a++)g[a]+=c[a];}
   else{const int*q3=tri+t*3;float w=1-U-V;for(int a=0;a<3;a++){float al=w*C[3*q3[0]+a]+U*C[3*q3[1]+a]+V*C[3*q3[2]+a];float li=w*D[3*q3[0]+a]+U*D[3*q3[1]+a]+V*D[3*q3[2]+a];g[a]+=fminf(al*E[q3[0]]*emk,4.f)+al*li*bounce;}}}
  for(int a=0;a<3;a++)out[3*i+a]=D[3*i+a]+g[a]/nd_;}
 free(nd);free(ix);free(cen);free(bb);free(D);}
