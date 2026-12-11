from pathlib import Path
import sys
from PIL import Image
sys.path.insert(0,'test')
from arcade_model import pixel
# A compact preview of the entire loop. The scene model is independently
# compared to RTL by scene-vectors.py; the still comes from actual output pins.
frames=[]
palette=[]
for rgb in range(64):
 palette.extend((((rgb>>4)&3)*85,((rgb>>2)&3)*85,(rgb&3)*85))
palette.extend([0]*(768-len(palette)))
for f in range(0,512,4):
 im=Image.new('P',(320,240));im.putpalette(palette)
 im.putdata([pixel(x*2,y*2,f) for y in range(240) for x in range(320)])
 frames.append(im)
frames[0].save('preview/alien-patrol.gif',save_all=True,append_images=frames[1:],duration=[70 if i%3 else 60 for i in range(len(frames))],loop=0,optimize=True,disposal=1)
print('Saved automatic loop preview')
