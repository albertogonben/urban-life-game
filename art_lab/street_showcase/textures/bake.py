from pathlib import Path
from PIL import Image
import numpy as np
p=Path(__file__).resolve().parent
r=np.random.default_rng(42)
def texture(name,color,grain,stretch=1):
 a=r.normal(0,grain,(512,512))
 for n in (16,64,160):
  a+=np.array(Image.fromarray(r.normal(0,grain*.45,(n,max(2,n//stretch))).astype('f')).resize((512,512)))
 if name=='road':
  b=np.array(Image.open(p.parent/'sources/asphalt.jpg').convert('L').resize((512,512)),float)
  a+=(b-b.mean())*.55
 Image.fromarray(np.clip(color+a[:,:,None],0,255).astype('uint8')).save(p/(name+'.jpg'),quality=94)
texture('road',[83,84,98],4)
texture('stone',[172,154,144],5)
texture('plaster',[248,235,216],4)
texture('wood',[182,106,58],9,32)
