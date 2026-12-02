"""Genera los íconos de la app web (los que se ven al instalarla en el
celular o el computador) a partir de assets/logo/logo.png.

Diseño: fondo negro con un brillo dorado suave en el centro, la moneda del
logo con sombra, y en los íconos "maskable" la moneda queda dentro de la
zona segura, para que Android la recorte en círculo, gota o cuadrado sin
cortar el logo ni dejar bordes blancos.

Lo ejecuta la publicación automática después de "flutter build web":
    python3 tool/web/iconos.py build/web
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFilter

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
LOGO = os.path.join(RAIZ, 'assets', 'logo', 'logo.png')

CENTRO = (52, 38, 12)
BORDE = (9, 9, 13)


def fondo(n):
    """Degradado redondo: dorado muy oscuro en el centro, casi negro afuera."""
    grande = 256
    img = Image.new('RGB', (grande, grande))
    px = img.load()
    c = (grande - 1) / 2
    for y in range(grande):
        for x in range(grande):
            d = min(1.0, (((x - c) ** 2 + (y - c) ** 2) ** 0.5) / (c * 1.15))
            t = d ** 1.6
            px[x, y] = tuple(round(CENTRO[i] * (1 - t) + BORDE[i] * t) for i in range(3))
    return img.resize((n, n), Image.LANCZOS).convert('RGBA')


def circulo(n, diametro, color, desenfoque, dy=0):
    capa = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(capa)
    x0 = (n - diametro) / 2
    y0 = (n - diametro) / 2 + dy
    d.ellipse((x0, y0, x0 + diametro, y0 + diametro), fill=color)
    return capa.filter(ImageFilter.GaussianBlur(desenfoque))


def icono(n, proporcion):
    logo = Image.open(LOGO).convert('RGBA')
    logo = logo.crop(logo.getbbox())
    diametro = round(n * proporcion)
    img = fondo(n)
    # Brillo dorado detrás de la moneda y sombra debajo.
    img = Image.alpha_composite(img, circulo(n, diametro * 1.06, (255, 190, 70, 70), n * 0.05))
    img = Image.alpha_composite(img, circulo(n, diametro * 0.98, (0, 0, 0, 170), n * 0.025, dy=n * 0.02))
    moneda = logo.resize((diametro, diametro), Image.LANCZOS)
    capa = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    capa.paste(moneda, ((n - diametro) // 2, (n - diametro) // 2), moneda)
    img = Image.alpha_composite(img, capa)
    return img.convert('RGB')


def main():
    destino = sys.argv[1] if len(sys.argv) > 1 else os.path.join(RAIZ, 'web')
    carpeta = os.path.join(destino, 'icons')
    os.makedirs(carpeta, exist_ok=True)
    salidas = {
        'icono-any-192.png': (192, 0.86),
        'icono-any-512.png': (512, 0.86),
        # Zona segura de Android: un círculo del 80 %. La moneda va al 74 %.
        'icono-maskable-192.png': (192, 0.74),
        'icono-maskable-512.png': (512, 0.74),
        'icono-apple-180.png': (180, 0.82),
    }
    for nombre, (n, proporcion) in salidas.items():
        icono(n, proporcion).save(os.path.join(carpeta, nombre), optimize=True)
    icono(64, 0.9).save(os.path.join(destino, 'favicon.png'), optimize=True)
    print('Íconos listos en', carpeta)


if __name__ == '__main__':
    main()
