"""Makes the small icon font from Material Design Icons (Apache License 2.0).
Usage: python3 make_icons.py <materialdesignicons-webfont.ttf>
Writes resources/fonts/Icons.fnt and Icons.png. Needs Pillow.
Every icon sits in the middle of a line LINE pixels tall, at the size it is shown."""
import sys, os
from PIL import Image, ImageDraw, ImageFont
out=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','resources','fonts')
LINE=32; W=128; H=64
# letter, code point in the icon set, size
ICONS=[('c',0xF015F,27),('f',0xF0DFA,26),('s',0xF15C8,28),('b',0xF0806,24),('d',0xF01E6,25)]
im=Image.new('L',(W,H),0); x=y=1; lines=[]
for letter,code,size in ICONS:
    f=ImageFont.truetype(sys.argv[1],size); g=Image.new('L',(64,64),0); ImageDraw.Draw(g).text((16,48),chr(code),font=f,fill=255,anchor='ls')
    g=g.crop(g.getbbox()); w,h=g.size
    if x+w+1>W: x=1; y+=LINE
    im.paste(g,(x,y))
    lines.append(f'char id={ord(letter)} x={x} y={y} width={w} height={h} xoffset=0 yoffset={(LINE-h)//2} xadvance={w} page=0 chnl=15')
    print(letter,w,h); x+=w+2
im.convert('RGB').save(os.path.join(out,'Icons.png'),optimize=True)
open(os.path.join(out,'Icons.fnt'),'w').write('\n'.join([
  f'info face="Icons" size={LINE} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=1,1 outline=0',
  f'common lineHeight={LINE} base={LINE} scaleW={W} scaleH={H} pages=1 packed=0 alphaChnl=0 redChnl=0 greenChnl=0 blueChnl=0',
  'page id=0 file="Icons.png"',f'chars count={len(ICONS)}']+lines)+'\n')
