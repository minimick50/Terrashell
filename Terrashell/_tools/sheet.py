# sheet.py out.png cols width pic...   lay pictures side by side
import sys
from PIL import Image
o,c,w=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); I=[Image.open(p).convert('RGB') for p in sys.argv[4:]]; I=[i.resize((w,int(i.height*w/i.width)),Image.LANCZOS) for i in I]; h=I[0].height
s=Image.new('RGB',(c*(w+4),((len(I)+c-1)//c)*(h+4)))
for k,i in enumerate(I): s.paste(i,((k%c)*(w+4),(k//c)*(h+4)))
s.save(o)
