"""Makes the watch's bitmap fonts from Barlow (SIL Open Font License 1.1).
Usage: python3 make_fonts.py <folder with barlow-300.ttf ... barlow-600.ttf>
Writes resources/fonts/* and source/FontBase.mc. Needs Pillow."""
import sys, os
from PIL import Image, ImageDraw, ImageFont
src=sys.argv[1]; root=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'); out=os.path.join(root,'resources','fonts')
date=''.join(sorted(set('SunMonTueWedThuFriSatJanFebMarAprMayJunJulAugSepOctNovDec 0123456789')))
FONTS=[('TimeBold','TIME',600,100,'0123456789:'),('TimeThin','TIME_THIN',300,96,'0123456789:'),
 ('DateText','DATE',500,30,date),('DateThin','DATE_THIN',400,25,date),('BodyText','TEXT',500,28,' -.0123456789CFUV°'),
 ('BodyBold','BOLD',600,28,'-.%0123456789hk'),('BigNumber','BIG',600,41,'-0123456789'),('SmallText','SMALL',500,25,' 0123456789AMP')]
bases=[]; xml=[]
for id,const,w,size,chars in FONTS:
    f=ImageFont.truetype(os.path.join(src,f'barlow-{w}.ttf'),size)
    boxes={c:f.getbbox(c,anchor='ls') for c in chars}
    top=-min(b[1] for b in boxes.values()); bot=max(b[3] for b in boxes.values())
    for W in (64,128,256,512):
        x=y=1; rows=[]; rh=0; pos={}
        ok=True
        for c in chars:
            b=boxes[c]; gw,gh=max(1,b[2]-b[0]),max(1,b[3]-b[1])
            if gw+2>W: ok=False; break
            if x+gw+1>W: x=1; y+=rh+2; rh=0
            pos[c]=(x,y,gw,gh); x+=gw+2; rh=max(rh,gh)
        H=y+rh+1
        if ok and H<=W: break
    P=64
    while P<H: P*=2
    im=Image.new('L',(W,P),0); d=ImageDraw.Draw(im); lines=[]
    for c in chars:
        px,py,gw,gh=pos[c]; b=boxes[c]
        if c!=' ': d.text((px-b[0],py-b[1]),c,font=f,fill=255,anchor='ls')
        lines.append(f'char id={ord(c)} x={px} y={py} width={gw} height={gh} xoffset={b[0]} yoffset={top+b[1]} xadvance={round(f.getlength(c))} page=0 chnl=15')
    im.convert('RGB').save(os.path.join(out,id+'.png'),optimize=True)
    open(os.path.join(out,id+'.fnt'),'w').write('\n'.join([
      f'info face="Barlow" size={size} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=1,1 outline=0',
      f'common lineHeight={top+bot} base={top} scaleW={W} scaleH={P} pages=1 packed=0 alphaChnl=0 redChnl=0 greenChnl=0 blueChnl=0',
      f'page id=0 file="{id}.png"',f'chars count={len(chars)}']+lines)+'\n')
    bases.append(f'    const {const} = {top};'); xml.append(f'    <font id="{id}" filename="{id}.fnt" antialias="true"/>')
    print(id,W,P,'base',top,'line',top+bot)
open(os.path.join(out,'fonts.xml'),'w').write('<?xml version="1.0" encoding="UTF-8"?>\n<fonts>\n'+'\n'.join(xml)+'\n    <!-- Written by tools/make_icons.py -->\n    <font id="Icons" filename="Icons.fnt" antialias="true"/>\n</fonts>\n')
open(os.path.join(root,'source','FontBase.mc'),'w').write('// Top of the line to the baseline, in pixels, for each font.\n// Written by tools/make_fonts.py.\nmodule FontBase {\n'+'\n'.join(bases)+'\n}\n')
