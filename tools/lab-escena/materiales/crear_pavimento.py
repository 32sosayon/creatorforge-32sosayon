"""Mapa procedural de adoquines húmedos, sin recursos externos (Python 3.9+)."""
from argparse import ArgumentParser
from pathlib import Path
import math
import struct
import zlib


def smooth(t):
    t = max(0.0, min(1.0, t))
    return t*t*(3-2*t)


def hash2(x, y, seed):
    t = (x*374761393 + y*668265263 + seed*362437) & 0xffffffff
    t = ((t ^ (t >> 13)) * 1274126177) & 0xffffffff
    return (t ^ (t >> 16)) / 4294967295


def noise(x, y, cells, seed):
    u, v = x*cells/256, y*cells/256
    i, j = math.floor(u), math.floor(v)
    t, s = smooth(u-i), smooth(v-j)
    a, b = [hash2((i+k) % cells, j % cells, seed) for k in range(2)]
    c, d = [hash2((i+k) % cells, (j+1) % cells, seed) for k in range(2)]
    return ((1-t)*a+t*b)*(1-s) + ((1-t)*c+t*d)*s


def field(x, y):
    x, y = x % 256, y % 256
    row, fy = divmod(y, 32)
    col, fx = divmod(x + (row % 2)*16, 32)
    grain = hash2(x, y, 24)
    blotch = noise(x, y, 20, 4)
    grit = noise(x, y, 80, 15)
    tone = hash2(int(col)%8, int(row)%8, 6)
    edge = min(fx, 32-fx, fy, 32-fy)
    bevel = smooth((edge-.4)/2.6)
    # Low-frequency mask produces irregular patches, not baked reflections.
    wet = smooth((.57 - (.73*noise(x,y,5,9)+.27*noise(x,y,13,17)))/.19)
    h = 2.8*bevel + bevel*(.24*grit+.12*grain+.21*blotch)
    base = 104 + 24*(tone-.5) + 23*(blotch-.5) + 15*(grain-.5)
    base = (42+5*grit)*(1-bevel) + base*bevel
    color = (base*(1-.17*wet)+6, base*(1-.14*wet)+1, base*(1-.10*wet)-3)
    rough = (1-bevel)*.83 + bevel*(.78-.61*wet+.08*(grit-.5))
    return color, rough, h


def b(v):
    return min(255, max(0, round(v)))


def sample_maps(x, y):
    color, rough, _ = field(x,y)
    dx = (field(x+1,y)[2]-field(x-1,y)[2])*.45
    dy = (field(x,y+1)[2]-field(x,y-1)[2])*.45
    length = math.sqrt(dx*dx+dy*dy+1)
    # Image rows point down; OpenGL tangent +Y points up.
    normal = tuple(b((.5+.5*v/length)*255) for v in (-dx,dy,1))
    return tuple(b(c) for c in color), (b(rough*255),)*3, normal


def chunk(tag, data):
    return struct.pack('>I', len(data)) + tag + data + struct.pack('>I', zlib.crc32(tag+data))


def png(rows):
    head = struct.pack('>IIBBBBB', 256, 256, 8, 2, 0, 0, 0)
    return (b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR',head)
            + chunk(b'IDAT',zlib.compress(b''.join(b'\0'+row for row in rows),9))
            + chunk(b'IEND',b''))


def generate(out):
    out.mkdir(parents=True, exist_ok=True)
    names = ('albedo-sRGB', 'rugosidad-lineal', 'normal-OpenGL-Y+')
    maps = [[], [], []]
    for y in range(256):
        rows = [bytearray(), bytearray(), bytearray()]
        for x in range(256):
            for line, rgb in zip(rows,sample_maps(x,y)):
                line.extend(rgb)
        for image, row in zip(maps,rows):
            image.append(row)
    for name, rows in zip(names, maps):
        (out/(name+'.png')).write_bytes(png(rows))
    return maps


def checks(maps):
    low, high, every_normal = 255, 0, []
    for k in range(256):
        # Check exact sampling equivalence on wrapped positions, including normals.
        assert sample_maps(-1,k)==sample_maps(255,k)==sample_maps(511,k)
        assert sample_maps(256,k)==sample_maps(0,k)
        assert sample_maps(k,-1)==sample_maps(k,255)==sample_maps(k,511)
        assert sample_maps(k,256)==sample_maps(k,0)
    for y in range(256):
        for x in range(256):
            q = maps[1][y][x*3]
            low, high = min(low,q), max(high,q)
            n = [2*v/255-1 for v in maps[2][y][x*3:x*3+3]]
            every_normal.append(abs(math.hypot(*n)-1))
    assert low<=65 and high>=200 and max(every_normal)<.009
    print(f'256×256 RGB ×3; bordes periódicos; rugosidad {low}–{high}/255; '
          f'error máx. longitud normal {max(every_normal):.4f}.')


if __name__ == '__main__':
    p = ArgumentParser(description=__doc__)
    p.add_argument('--salida',type=Path,default=Path('mapas'))
    p.add_argument('--verificar',action='store_true')
    a = p.parse_args()
    m = generate(a.salida)
    if a.verificar:
        checks(m)
