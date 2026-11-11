// Omen app icon: three concepts on Omen's indigo, rendered flat with the icon-design generator.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
// The icon-design skill's generator; ICON_DESIGN_GLASS overrides where it lives.
const glass = process.env.ICON_DESIGN_GLASS ?? path.join(os.homedir(), '.claude/skills/icon-design/references/glass.mjs');
const {icon, SQ} = await import(glass);
const W = '#fff';
const cloud = `<rect x="50" y="146" width="164" height="56" rx="28" fill="${W}"/><circle cx="98" cy="148" r="38" fill="${W}"/><circle cx="148" cy="130" r="50" fill="${W}"/>`;
const tile = ['#6A62F0', '#2E2A9E'];
const gold = ['#FFE58A', '#F2B92C'];
const specs = [
  {id: 'sun', name: 'Sun', tile, layers: [
    {kind: 'color', c: gold, y: [44, 140], mask: `<circle cx="180" cy="92" r="48" fill="${W}"/>`},
    {kind: 'white', y: [80, 202], mask: cloud}]},
  {id: 'moon', name: 'Moon', tile, layers: [
    {kind: 'color', c: gold, y: [40, 150], mask: `<circle cx="172" cy="96" r="56" fill="${W}"/><circle cx="200" cy="74" r="46" fill="#000"/>`},
    {kind: 'white', y: [80, 202], mask: cloud}]},
  {id: 'spark', name: 'Spark', tile, layers: [
    {kind: 'color', c: gold, y: [44, 124], mask: `<path d="M178 44c5 26 14 35 40 40-26 5-35 14-40 40-5-26-14-35-40-40 26-5 35-14 40-40z" fill="${W}" stroke="${W}" stroke-width="6" stroke-linejoin="round"/>`},
    {kind: 'white', y: [80, 202], mask: cloud}]},
];
for (const s of specs) fs.writeFileSync(`omen-${s.id}.svg`, icon(s, 'flat'));

// iOS wants an opaque, full-bleed square (the system applies the mask): swap the squircle for a full tile and crop to it.
const chosen = icon(specs.find(s => s.id === 'spark'), 'flat');
fs.writeFileSync('omen-ios.svg', chosen
  .replaceAll(`<path d="${SQ}"`, '<rect x="0" y="0" width="256" height="256"')
  .replace('viewBox="0 0 256 256"', 'viewBox="10 10 236 236" width="1024" height="1024"'));
