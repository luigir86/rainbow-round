// The PNGs of the icon, from tool/icon/icon.svg (written by icon.py), with
// Playwright's Chromium:  node tool/icon/render.js
// Launchers show the middle 72 of the 108 canvas, so the round icons are cut
// from that; the maskable and store icons keep the whole canvas, which their
// masks crop themselves.
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const root = path.join(__dirname, '..', '..');
const svg = fs.readFileSync(path.join(__dirname, 'icon.svg'), 'utf8');
const res = 'android/app/src/main/res';
const round = [
  [`${res}/mipmap-mdpi/ic_launcher.png`, 48],
  [`${res}/mipmap-hdpi/ic_launcher.png`, 72],
  [`${res}/mipmap-xhdpi/ic_launcher.png`, 96],
  [`${res}/mipmap-xxhdpi/ic_launcher.png`, 144],
  [`${res}/mipmap-xxxhdpi/ic_launcher.png`, 192],
  ['web/icons/Icon-192.png', 192],
  ['web/icons/Icon-512.png', 512],
  ['web/favicon.png', 32],
];
const full = [
  ['web/icons/Icon-maskable-192.png', 192],
  ['web/icons/Icon-maskable-512.png', 512],
  ['tool/icon/play_store_512.png', 512],
];

function page(size, cut) {
  const canvas = cut ? (size * 108) / 72 : size;
  const offset = (size - canvas) / 2;
  return `<!DOCTYPE html><html><body style="margin:0;background:transparent">
<div style="width:${size}px;height:${size}px;overflow:hidden;position:relative;border-radius:${cut ? '50%' : '0'}">
<div style="position:absolute;left:${offset}px;top:${offset}px;width:${canvas}px;height:${canvas}px">
${svg.replace('<svg ', '<svg width="100%" height="100%" ')}</div></div></body></html>`;
}

(async () => {
  const browser = await chromium.launch();
  for (const [list, cut] of [[round, true], [full, false]]) {
    for (const [file, size] of list) {
      const p = await browser.newPage({ viewport: { width: size, height: size } });
      await p.setContent(page(size, cut));
      await p.screenshot({ path: path.join(root, file), omitBackground: true });
      await p.close();
    }
  }
  await browser.close();
})();
