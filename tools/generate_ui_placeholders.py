"""Placeholders do HUD: moeda 16x16 (assets/ui/moeda.png). Só cria se ainda não existir (não
sobrescreve a arte definitiva). Uso: python3 tools/generate_ui_placeholders.py   (requer Pillow)
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent


def coin():
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse([1, 1, 14, 14], fill=(176, 120, 30, 255))  # borda escura
    d.ellipse([2, 2, 13, 13], fill=(244, 196, 64, 255))
    d.ellipse([4, 4, 11, 11], fill=(226, 168, 42, 255))
    d.line([6, 5, 6, 10], fill=(255, 232, 140, 255))  # brilho / marca
    d.line([9, 5, 9, 10], fill=(160, 104, 24, 255))
    d.point((4, 4), fill=(255, 248, 200, 255))
    return im


def main():
    target = ROOT / "assets/ui/moeda.png"
    target.parent.mkdir(parents=True, exist_ok=True)
    if not target.exists():
        coin().save(target)
        print("moeda criada")


if __name__ == "__main__":
    main()
