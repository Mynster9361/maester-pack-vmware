"""Renders the pack banners (tools/assets/<folder>-banner.png, 1200 x 630) from tools/assets/banner.html.

Usage (from the repository root):
    python tools/make_banner.py

Needs Microsoft Edge or Google Chrome for the headless screenshot, and Pillow to check the result. Then run
python tools/build_packs.py, which copies each banner into its pack as assets/banner.png.
"""
import os
import shutil
import subprocess
import sys
import tempfile

from PIL import Image

TOOLS = os.path.dirname(os.path.abspath(__file__))
ASSETS = os.path.join(TOOLS, 'assets')
BANNERS = [('esxi8', '8.0'), ('esxi9', '9.0')]
COUNT = 134
AUTHOR = 'Mynster9361'
BROWSERS = [
    r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe',
    r'C:\Program Files\Microsoft\Edge\Application\msedge.exe',
    r'C:\Program Files\Google\Chrome\Application\chrome.exe',
    shutil.which('msedge') or '', shutil.which('google-chrome') or '', shutil.which('chromium') or '',
]


def browser():
    for path in BROWSERS:
        if path and os.path.exists(path):
            return path
    raise SystemExit('Install Microsoft Edge or Google Chrome to render the banners.')


def render(folder, version):
    with open(os.path.join(ASSETS, 'banner.html'), encoding='utf-8') as f:
        html = f.read().replace('{{VERSION}}', version).replace('{{COUNT}}', str(COUNT)).replace('{{AUTHOR}}', AUTHOR)
    work = tempfile.mkdtemp()
    page = os.path.join(work, 'banner.html')
    with open(page, 'w', encoding='utf-8') as f:
        f.write(html)
    shot = os.path.join(work, 'shot.png')
    subprocess.run([browser(), '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
                    '--window-size=1200,630', f'--screenshot={shot}', 'file:///' + page.replace('\\', '/')],
                   check=True, capture_output=True, timeout=120)
    image = Image.open(shot).convert('RGB')
    if image.size != (1200, 630):
        image = image.crop((0, 0, 1200, 630))
    target = os.path.join(ASSETS, f'{folder}-banner.png')
    image.save(target, optimize=True)
    size = os.path.getsize(target)
    if size > 1024 * 1024:
        raise SystemExit(f'{target} is {size} bytes; a banner must be at most 1 MB.')
    shutil.rmtree(work, ignore_errors=True)
    print(f'{target}: {image.size[0]} x {image.size[1]}, {size // 1024} KB')


if __name__ == '__main__':
    for folder, version in BANNERS:
        render(folder, version)
    sys.exit(0)
