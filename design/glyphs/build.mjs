// Renders each glyph to a transparent 192 px PNG in the shared asset catalog, using headless Chrome.
// Run: node design/glyphs/build.mjs
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import {execFileSync} from 'node:child_process';
import {glyphs} from './glyphs.mjs';

const root = path.resolve(path.dirname(new URL(import.meta.url).pathname), '../..');
const catalog = path.join(root, 'Shared/Glyphs.xcassets');
const chrome = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'omen-glyphs-'));
const px = 192;

fs.mkdirSync(catalog, {recursive: true});
fs.writeFileSync(path.join(catalog, 'Contents.json'), JSON.stringify({info: {author: 'xcode', version: 1}}, null, 2) + '\n');
for (const [name, art] of Object.entries(glyphs)) {
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" width="${px}" height="${px}">${art}</svg>`;
  fs.writeFileSync(path.join(root, 'design/glyphs', `${name}.svg`), svg + '\n');
  const html = path.join(tmp, `${name}.html`);
  fs.writeFileSync(html, `<html><body style="margin:0;background:transparent">${svg}</body></html>`);
  const set = path.join(catalog, `${name}.imageset`);
  fs.mkdirSync(set, {recursive: true});
  execFileSync(chrome, ['--headless', '--disable-gpu', '--hide-scrollbars', `--window-size=${px},${px}`,
    '--default-background-color=00000000', `--screenshot=${path.join(set, `${name}.png`)}`, `file://${html}`], {stdio: 'ignore'});
  fs.writeFileSync(path.join(set, 'Contents.json'), JSON.stringify({
    images: [{filename: `${name}.png`, idiom: 'universal'}],
    info: {author: 'xcode', version: 1},
  }, null, 2) + '\n');
}
console.log(`${Object.keys(glyphs).length} glyphs written to ${catalog}`);
execFileSync('swift', [path.join(root, 'design/glyphs/ink.swift')], {cwd: root, stdio: 'inherit'});
