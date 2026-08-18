#!/usr/bin/env python3
"""
build_shaderpack.py (generator for textures and ZIP)
Run locally: pip install pillow numpy
Then: python build_shaderpack.py
Produces HyperIA-CloudRain-POM.zip with shaders/ and textures/
"""
import os
import zipfile
import random
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter, ImageDraw

OUT_ZIP = "HyperIA-CloudRain-POM.zip"
ROOT = Path("HyperIA-CloudRain-POM_tmp")
SHADERS_DIR = ROOT / "shaders"
TEXTURES_DIR = SHADERS_DIR / "textures"

def ensure_dirs():
    for d in [SHADERS_DIR, TEXTURES_DIR]:
        d.mkdir(parents=True, exist_ok=True)

# Lightweight generators (placeholders) - for full quality replace with production code
def generate_placeholder_png(path, w, h, color=(128,128,128)):
    img = Image.new('RGB', (w,h), color)
    img.save(path)
    print(f"Saved placeholder: {path}")


def write_file(path, content):
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(content)


def build_all():
    ensure_dirs()
    # copy shaders from repo into temp folder
    # Note: users should run this script from repo root where shaders/ already exist; for convenience we write minimal placeholders
    write_file(SHADERS_DIR / 'gbuffers_terrain.vsh', open('shaders/gbuffers_terrain.vsh').read())
    write_file(SHADERS_DIR / 'gbuffers_terrain.fsh', open('shaders/gbuffers_terrain.fsh').read())
    write_file(SHADERS_DIR / 'common.glsl', open('shaders/common.glsl').read())
    write_file(SHADERS_DIR / 'world.fsh', open('shaders/world.fsh').read())
    write_file(SHADERS_DIR / 'water.vsh', open('shaders/water.vsh').read())
    write_file(SHADERS_DIR / 'water.fsh', open('shaders/water.fsh').read())
    write_file(SHADERS_DIR / 'composite.fsh', open('shaders/composite.fsh').read())
    write_file(SHADERS_DIR / 'wetness_update.fsh', open('shaders/wetness_update.fsh').read())
    write_file(SHADERS_DIR / 'final.fsh', open('shaders/final.fsh').read())
    write_file(SHADERS_DIR / 'presets.properties', open('shaders/presets.properties').read())
    write_file(ROOT / 'README_installation.md', open('README_installation.md').read())
    # generate placeholder textures
    generate_placeholder_png(TEXTURES_DIR / 'cloud_noise.png', 2048, 1024, (180,180,200))
    generate_placeholder_png(TEXTURES_DIR / 'rain_normal.png', 2048, 1024, (128,128,255))
    generate_placeholder_png(TEXTURES_DIR / 'rain_particles.png', 512, 128, (255,255,255))
    generate_placeholder_png(TEXTURES_DIR / 'water_normal.png', 2048, 1024, (128,128,200))
    generate_placeholder_png(TEXTURES_DIR / 'caustics.png', 1024, 1024, (220,220,255))
    # pack
    with zipfile.ZipFile(OUT_ZIP, 'w', compression=zipfile.ZIP_DEFLATED) as z:
        for folder, _, files in os.walk(ROOT):
            for file in files:
                fpath = os.path.join(folder, file)
                arcname = os.path.relpath(fpath, ROOT)
                z.write(fpath, os.path.join('shaders', arcname) if arcname != 'README_installation.md' else arcname)
    print(f"Packed {OUT_ZIP}")

if __name__ == '__main__':
    build_all()
