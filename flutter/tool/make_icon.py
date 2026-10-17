"""Draw the Mitr app icon and write every platform size.

Usage: python3 tool/make_icon.py
Mark: two overlapping circles, peach and ivory, on deep teal; where they
meet is soft sage. Two people side by side: warm companionship.
Writes iOS AppIcon + LaunchImage, Android mipmaps, web icons and favicon.
"""
import json
import pathlib

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent
TEAL = (0x2F, 0x66, 0x5B)
IVORY = (0xFA, 0xF7, 0xF2)
SAGE = (0xDC, 0xE8, 0xDF)
PEACH = (0xF2, 0xC6, 0xAE)
SS = 4  # supersampling for smooth edges


def mark(size, background):
    """The two-circle mark on [background] (None = transparent)."""
    s = size * SS
    img = Image.new('RGBA', (s, s), background + (255,) if background else (0, 0, 0, 0))
    r = 0.25 * s
    left = (0.39 * s, 0.53 * s)
    right = (0.61 * s, 0.47 * s)

    def disc(c):
        m = Image.new('L', (s, s), 0)
        ImageDraw.Draw(m).ellipse((c[0] - r, c[1] - r, c[0] + r, c[1] + r), fill=255)
        return m

    a, b = disc(left), disc(right)
    both = Image.composite(a, Image.new('L', (s, s), 0), b)
    img.paste(PEACH, mask=a)
    img.paste(IVORY, mask=b)
    img.paste(SAGE, mask=both)
    return img.resize((size, size), Image.LANCZOS)


def save(img, path, alpha=False):
    path.parent.mkdir(parents=True, exist_ok=True)
    (img if alpha else img.convert('RGB')).save(path)


def main():
    master = mark(1024, TEAL)

    ios = ROOT / 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
    for i in json.loads((ios / 'Contents.json').read_text())['images']:
        px = round(float(i['size'].split('x')[0]) * int(i['scale'][0]))
        save(master.resize((px, px), Image.LANCZOS), ios / i['filename'])

    launch = ROOT / 'ios/Runner/Assets.xcassets/LaunchImage.imageset'
    for name, px in [('LaunchImage.png', 120), ('LaunchImage@2x.png', 240), ('LaunchImage@3x.png', 360)]:
        save(mark(px, None), launch / name, alpha=True)

    res = ROOT / 'android/app/src/main/res'
    for d, px in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]:
        save(master.resize((px, px), Image.LANCZOS), res / f'mipmap-{d}/ic_launcher.png')

    web = ROOT / 'web'
    for name, px in [('icons/Icon-192.png', 192), ('icons/Icon-512.png', 512),
                     ('icons/Icon-maskable-192.png', 192), ('icons/Icon-maskable-512.png', 512),
                     ('favicon.png', 32)]:
        save(master.resize((px, px), Image.LANCZOS), web / name)
    print('icons written')


if __name__ == '__main__':
    main()
