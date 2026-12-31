#!/usr/bin/env python3
"""Draws Rainbow Round's icon, in every form Android and the web want.

    python3 tool/icon/icon.py [ruota|fiore|arcobaleno|biscotto]
    node tool/icon/render.js        # the PNGs, from the SVGs written here

The shapes are on Android's adaptive-icon canvas of 108 x 108, centred on 54,
inside the 66-wide circle that every launcher mask keeps. The colours are the
app's: the ground of RoundPalette.anthracite and the notes at rest of
NoteColors (lib/app/palette.dart, lib/app/theme.dart).
"""
import math, os, re, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
REST = ['#FFA491', '#FFE48A', '#7CD9A3', '#B1EBFF', '#A4B9FF', '#E6D2FF', '#FAA6E6']
GROUND = '#1F2022'; TOUCH = '#BDC2C9'; ACTIVE = '#ECEDEF'
C = 54.0
def P(r,a): return (C+r*math.cos(a), C+r*math.sin(a))
def f(p): return f"{p[0]:.3f} {p[1]:.3f}"
def slice_path(i,n,rIn,rOut,cOut,cIn,gap):
    half=math.pi/n; mid=-math.pi/2+i*2*math.pi/n; a0=mid-half; a1=mid+half
    dOut=math.asin((gap/2+cOut)/(rOut-cOut)); dIn=math.asin((gap/2+cIn)/(rIn+cIn))
    def foot(rc,phi,c,side):
        cx,cy=P(rc,phi)
        if side==1: nx,ny=-math.sin(a1),math.cos(a1)
        else: nx,ny=math.sin(a0),-math.cos(a0)
        return (cx+c*nx,cy+c*ny)
    s=[]
    s.append("M "+f(P(rOut,a0+dOut)))
    s.append(f"A {rOut} {rOut} 0 0 1 "+f(P(rOut,a1-dOut)))
    s.append(f"A {cOut} {cOut} 0 0 1 "+f(foot(rOut-cOut,a1-dOut,cOut,1)))
    s.append("L "+f(foot(rIn+cIn,a1-dIn,cIn,1)))
    s.append(f"A {cIn} {cIn} 0 0 1 "+f(P(rIn,a1-dIn)))
    s.append(f"A {rIn} {rIn} 0 0 0 "+f(P(rIn,a0+dIn)))
    s.append(f"A {cIn} {cIn} 0 0 1 "+f(foot(rIn+cIn,a0+dIn,cIn,0)))
    s.append("L "+f(foot(rOut-cOut,a0+dOut,cOut,0)))
    s.append(f"A {cOut} {cOut} 0 0 1 "+f(P(rOut,a0+dOut)))
    return " ".join(s)+" Z"
def cookie(R,amp,k=7,rot=-math.pi/2,N=420):
    pts=[]
    for j in range(N):
        t=2*math.pi*j/N
        r=R*(1+amp*math.cos(k*(t-rot)))
        pts.append(P(r,t))
    return "M "+" L ".join(f(p) for p in pts)+" Z"
def ruota(mono=False):
    b=''.join(f'<path d="{slice_path(i,7,18.5,33,5.2,2.8,2.6)}" fill="{"#fff" if mono else REST[i]}"/>' for i in range(7))
    b+=f'<path d="{cookie(14.2,0.075)}" fill="{"#fff" if mono else TOUCH}"/>'
    return b
def fiore(mono=False):
    b=''
    for i in range(7):
        a=-math.pi/2+i*2*math.pi/7
        x,y=P(21.5,a)
        b+=f'<circle cx="{x:.3f}" cy="{y:.3f}" r="10.6" fill="{"#fff" if mono else REST[i]}"/>'
    b+=f'<circle cx="54" cy="54" r="7.5" fill="{"#fff" if mono else ACTIVE}"/>'
    return b
def arcobaleno(mono=False):
    b=''; w=3.1; g=1.25
    for i in range(7):
        r=32-w/2-i*(w+g)
        y0=62
        b+=f'<path d="M {54-r:.3f} {y0} A {r:.3f} {r:.3f} 0 0 1 {54+r:.3f} {y0}" fill="none" stroke="{"#fff" if mono else REST[i]}" stroke-width="{w}" stroke-linecap="round"/>'
    return b
def biscotto(mono=False):
    # cookie split into seven coloured sectors with gaps, small dark hub
    b='<defs><clipPath id="ck"><path d="'+cookie(31.5,0.07)+'"/></clipPath></defs><g clip-path="url(#ck)">'
    for i in range(7):
        half=math.pi/7; mid=-math.pi/2+i*2*math.pi/7
        p0=P(60,mid-half); p1=P(60,mid+half)
        b+=f'<path d="M 54 54 L {f(p0)} A 60 60 0 0 1 {f(p1)} Z" fill="{"#fff" if mono else REST[i]}"/>'
    for i in range(7):
        a=-math.pi/2+i*2*math.pi/7+math.pi/7
        b+=f'<line x1="54" y1="54" x2="{f(P(60,a)).split()[0]}" y2="{f(P(60,a)).split()[1]}" stroke="{GROUND}" stroke-width="2.2"/>'
    b+='</g>'
    b+=f'<circle cx="54" cy="54" r="8.5" fill="{GROUND}"/>'
    return b

CONCEPTS = {'ruota': ruota, 'fiore': fiore, 'arcobaleno': arcobaleno, 'biscotto': biscotto}
# How much each drawing is shrunk, and moved down, to sit in the middle of the mask.
SCALE = {'ruota': 0.86, 'fiore': 0.86, 'arcobaleno': 0.88, 'biscotto': 0.83}
SHIFT = {'arcobaleno': 8 * 0.88}


def group(name, body):
    k = SCALE[name]
    return f'<g transform="translate(54 {54 + SHIFT.get(name, 0):.3f}) scale({k}) translate(-54 -54)">{body}</g>'


def svg(name, mono=False, ground=True):
    bg = f'<rect width="108" height="108" fill="{GROUND}"/>' if ground else ''
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108">{bg}'
            f'{group(name, CONCEPTS[name](mono))}</svg>\n')


def circle_path(cx, cy, r):
    return (f'M {cx - r:.3f} {cy:.3f} A {r} {r} 0 1 1 {cx + r:.3f} {cy:.3f} '
            f'A {r} {r} 0 1 1 {cx - r:.3f} {cy:.3f} Z')


def vector(name, mono=False):
    """The SVG as an Android vector drawable: same paths, same group."""
    s = CONCEPTS[name](mono)
    out = []
    clip = re.search(r'<clipPath id="ck"><path d="([^"]+)"/></clipPath>', s)
    if clip:
        out.append(f'<clip-path android:pathData="{clip.group(1)}"/>')
        s = s[clip.end():]
    for m in re.finditer(r'<(path|circle|line)([^>]*)/>', s):
        tag, attrs = m.group(1), dict(re.findall(r'([\w-]+)="([^"]*)"', m.group(2)))
        if tag == 'circle':
            d = circle_path(float(attrs['cx']), float(attrs['cy']), float(attrs['r']))
        elif tag == 'line':
            d = f"M {attrs['x1']} {attrs['y1']} L {attrs['x2']} {attrs['y2']}"
        else:
            d = attrs['d']
        if attrs.get('stroke') and attrs['stroke'] != 'none':
            cap = attrs.get('stroke-linecap', 'butt')
            out.append(f'<path android:pathData="{d}" android:strokeColor="{attrs["stroke"]}" '
                       f'android:strokeWidth="{attrs["stroke-width"]}" android:strokeLineCap="{cap}"/>')
        else:
            out.append(f'<path android:pathData="{d}" android:fillColor="{attrs["fill"]}"/>')
    k = SCALE[name]
    paths = '\n        '.join(out)
    return f'''<?xml version="1.0" encoding="utf-8"?>
<!-- Drawn by tool/icon/icon.py ({name}); change it there. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp" android:height="108dp"
    android:viewportWidth="108" android:viewportHeight="108">
    <group android:pivotX="54" android:pivotY="54" android:scaleX="{k}" android:scaleY="{k}"
        android:translateY="{SHIFT.get(name, 0):.3f}">
        {paths}
    </group>
</vector>
'''


def write(path, text):
    path = os.path.join(ROOT, path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w') as f:
        f.write(text)


if __name__ == '__main__':
    name = sys.argv[1] if len(sys.argv) > 1 else 'ruota'
    res = 'android/app/src/main/res/'
    write(res + 'drawable/ic_launcher_foreground.xml', vector(name))
    # Android 13's themed icons: the same shapes in one colour, which the
    # launcher tints.
    write(res + 'drawable/ic_launcher_monochrome.xml', vector(name, mono=True))
    write('tool/icon/icon.svg', svg(name))
