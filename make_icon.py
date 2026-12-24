import math
import pathlib
import struct
import zlib

NUIT = (11, 31, 58)
ORANGE = (255, 122, 0)
BLANC = (255, 255, 255)


def dessiner(size):
    rows = []
    r = size * 0.22
    for y in range(size):
        row = bytearray([0])
        for x in range(size):
            px, py = x + 0.5, y + 0.5
            cx = min(max(px, r), size - r)
            cy = min(max(py, r), size - r)
            if (px - cx) ** 2 + (py - cy) ** 2 > r * r:
                row += bytes((0, 0, 0, 0))
                continue
            c = NUIT
            dx, dy = px - size / 2, py - size / 2
            d = math.hypot(dx, dy)
            if size * 0.30 <= d <= size * 0.36:
                c = BLANC
            t, l = size * 0.07, size * 0.20
            if (abs(dx) <= t and abs(dy) <= l) or (abs(dy) <= t and abs(dx) <= l):
                c = ORANGE
            row += bytes(c + (255,))
        rows.append(bytes(row))
    return b''.join(rows)


def chunk(t, d):
    return struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d) & 0xFFFFFFFF)


def ecrire(path, size):
    raw = dessiner(size)
    data = (b'\x89PNG\r\n\x1a\n'
            + chunk(b'IHDR', struct.pack('>IIBBBBB', size, size, 8, 6, 0, 0, 0))
            + chunk(b'IDAT', zlib.compress(raw, 9))
            + chunk(b'IEND', b''))
    pathlib.Path(path).write_bytes(data)


if __name__ == '__main__':
    base = pathlib.Path('android/app/src/main/res')
    for nom, size in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
        d = base / f'mipmap-{nom}'
        if d.exists():
            ecrire(d / 'ic_launcher.png', size)
            print('icône', nom)
