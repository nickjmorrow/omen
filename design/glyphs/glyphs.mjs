// Omen's weather glyphs, drawn on a 48 x 48 grid. Colors are Omen's palette (OmenKit Palette.swift),
// plus orange for every other sun ray and electric blue for rain.
const T = '#ECE8F8', A = '#7FD6CF', B = '#4FA8FF', Q = '#9D94C8', G = '#F2C94C', O = '#F59A4A', W = 1.6, S = 0.36;
const rad = d => d * Math.PI / 180, f = n => n.toFixed(2);
const line = (x1, y1, x2, y2, c, w = W) => `<line x1="${f(x1)}" y1="${f(y1)}" x2="${f(x2)}" y2="${f(y2)}" stroke="${c}" stroke-width="${w}" stroke-linecap="round"/>`;
const poly = (p, c, w = 1.4, op = 1) => `<path d="M${p.map(q => f(q[0]) + ' ' + f(q[1])).join('L')}" fill="none" stroke="${c}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round" opacity="${op}"/>`;
function spiral(cx, cy, rmax, turns, dir, start) {
  const p = [], t1 = turns * 2 * Math.PI;
  for (let t = 0.2; t <= t1; t += 0.12) { const r = rmax * t / t1, a = start + dir * t; p.push([cx + r * Math.cos(a), cy + r * Math.sin(a)]); }
  return p;
}

// The cloud: three puffs, each with a faint spiral curling in.
const CL = 'M13.5 35h20a7.5 7.5 0 0 0 .8-14.96A10.5 10.5 0 0 0 14.1 20.6 7.3 7.3 0 0 0 13.5 35z';
const puffs = [[14.6, 28.6, 3.6, 1.6, -1, Math.PI / 2], [24.6, 22.4, 5.6, 1.9, 1, Math.PI / 2], [33.2, 28.2, 3.8, 1.6, 1, Math.PI / 2]];
const cloud = (tf = '') => `<g transform="${tf}"><path d="${CL}" fill="none" stroke="${T}" stroke-opacity="0.8" stroke-width="${W}" stroke-linejoin="round"/>${puffs.map(([x, y, r, t, d, a]) => poly(spiral(x, y, r, t + 0.25, d, a), T, 1.4, 0.45)).join('')}</g>`;
// What sits behind a cloud is cut away where the cloud is, so the glyph needs no background fill.
const behind = (cloudTf, art) => `<mask id="m"><rect width="48" height="48" fill="#fff"/><g transform="${cloudTf}"><path d="${CL}" fill="#000" stroke="#000" stroke-width="${W * 2}"/></g></mask><g mask="url(#m)">${art}</g>`;

// The sun: eight rays, each ending in a straight hook; every other ray orange.
function sun(tf = '') {
  let s = `<circle cx="24" cy="24" r="7" fill="none" stroke="${G}" stroke-width="${W}"/>`;
  for (let i = 0; i < 8; i++) {
    const c = i % 2 ? O : G, a = i * 45 - 90;
    const x1 = 24 + 11 * Math.cos(rad(a)), y1 = 24 + 11 * Math.sin(rad(a)), x2 = 24 + 17 * Math.cos(rad(a)), y2 = 24 + 17 * Math.sin(rad(a));
    s += line(x1, y1, x2, y2, c) + line(x2, y2, x2 + 4.5 * Math.cos(rad(a + 115)), y2 + 4.5 * Math.sin(rad(a + 115)), c);
  }
  return `<g transform="${tf}">${s}</g>`;
}
function moon(cx, cy, R, c = Q) {
  const r = R * 0.85, ox = cx + R * 0.55, oy = cy - R * 0.45;
  const dx = ox - cx, dy = oy - cy, d = Math.hypot(dx, dy), a = (R * R - r * r + d * d) / (2 * d), h = Math.sqrt(R * R - a * a);
  const mx = cx + a * dx / d, my = cy + a * dy / d, p1 = [mx + h * dy / d, my - h * dx / d], p2 = [mx - h * dy / d, my + h * dx / d];
  return `<path d="M${f(p1[0])} ${f(p1[1])}A${R} ${R} 0 1 0 ${f(p2[0])} ${f(p2[1])}A${r} ${r} 0 0 1 ${f(p1[0])} ${f(p1[1])}z" fill="none" stroke="${c}" stroke-width="${W}" stroke-linejoin="round"/>`;
}
const spark = (x, y, s, c = T) => line(x, y - s, x, y + s, c, 1.3) + line(x - s, y, x + s, y, c, 1.3);
const streak = (x, y, len = 5, c = B) => line(x, y, x - len * S, y + len, c);
const star = (x, y, r = 1.9, c = A) => [0, 60, 120].map(a => line(x - r * Math.cos(rad(a + 90)), y - r * Math.sin(rad(a + 90)), x + r * Math.cos(rad(a + 90)), y + r * Math.sin(rad(a + 90)), c, 1.3)).join('');
const dot = (x, y) => `<circle cx="${f(x)}" cy="${f(y)}" r="1.4" fill="${A}"/>`;
const wave = (x0, x1, y, amp = 1.3, len = 13) => { const p = []; for (let x = x0; x <= x1 + 0.01; x += 0.5) p.push([x, y + amp * Math.sin(2 * Math.PI * (x - x0) / len)]); return poly(p, Q, W); };
// Precipitation sits in staggered rows: three on top, two below set into the gaps.
const R1 = [[17, 31], [24.5, 31], [32, 31]], R2 = [[19.05, 39], [26.55, 39]], R2s = R2.map(([x, y]) => [x + 0.7, y]);
const rows = (a, b, r2 = R2) => R1.map(p => a(...p)).join('') + r2.map(p => b(...p)).join('');
function windLines() {
  let s = '';
  for (const [x0, y, x1, rc] of [[7, 15, 29, 5], [7, 24, 36, 5.5], [7, 33, 25, 4.5]]) {
    const p = [[x0, y], [x1, y]];
    for (let u = 0.04; u <= 1.001; u += 0.04) { const r = rc * (1 - u * 0.55), a = Math.PI / 2 - u * 1.05 * 2 * Math.PI; p.push([x1 + r * Math.cos(a), y - rc + r * Math.sin(a)]); }
    s += poly(p, Q, W);
  }
  return s;
}
function flake() {
  let s = '';
  for (let i = 0; i < 6; i++) {
    const a = i * 60 - 90, ex = 24 + 17 * Math.cos(rad(a)), ey = 24 + 17 * Math.sin(rad(a)), bx = 24 + 10 * Math.cos(rad(a)), by = 24 + 10 * Math.sin(rad(a));
    s += line(24, 24, ex, ey, A, 1.8) + line(bx, by, bx + 6.5 * Math.cos(rad(a - 38)), by + 6.5 * Math.sin(rad(a - 38)), A, 1.8) + line(bx, by, bx + 6.5 * Math.cos(rad(a + 38)), by + 6.5 * Math.sin(rad(a + 38)), A, 1.8);
  }
  return s;
}
const bolt = `<path d="M27 29l-5 7.5h5l-3.5 7.5" fill="none" stroke="${G}" stroke-width="${W}" stroke-linecap="round" stroke-linejoin="round"/>`;
const up = 'translate(0 -7)', pc = 'translate(1 9) scale(0.82)', sc = 'translate(1 2) scale(0.82)';

// Names match WeatherGlyph's raw values in OmenKit.
export const glyphs = {
  'clear': sun(),
  'clear-night': moon(22, 25, 13) + spark(37, 12, 2.6) + spark(41, 26, 1.8),
  'partly-cloudy': behind(pc, sun('translate(13.4 -2.6) scale(0.64)')) + cloud(pc),
  'partly-cloudy-night': behind(pc, `<g transform="translate(9 -4) scale(0.7)">${moon(24, 24, 13)}</g>`) + cloud(pc),
  'cloudy': cloud('translate(0 -3)'),
  'fog': cloud(up) + wave(11, 37, 35) + wave(15, 33, 41),
  'haze': sun('translate(6.72 0.72) scale(0.72)') + line(8, 36, 40, 36, Q) + line(12, 41, 36, 41, Q) + line(17, 46, 31, 46, Q),
  'windy': windLines(),
  'drizzle': cloud(up) + rows((x, y) => streak(x, y, 3), (x, y) => streak(x, y, 3)),
  'rain': cloud(up) + rows((x, y) => streak(x, y), (x, y) => streak(x, y)),
  'heavy-rain': cloud(up) + [[15.5, 30], [21.5, 30], [27.5, 30], [33.5, 30], [16.5, 38], [22.5, 38], [28.5, 38], [34.5, 38]].map(p => streak(...p, 5.5)).join(''),
  'sun-showers': behind(sc, sun('translate(19 -0.5) scale(0.5)')) + cloud(sc) + [[16, 34], [23, 34], [30, 34]].map(p => streak(...p, 5)).join('') + [[18, 42], [25, 42]].map(p => streak(...p, 4)).join(''),
  'thunderstorms': cloud(up) + streak(17, 31) + streak(35, 31) + streak(19.05, 39) + bolt,
  'snow': cloud(up) + rows((x, y) => star(x - 0.9, y + 2.5), (x, y) => star(x - 0.9, y + 2.5), R2s),
  'flurries': flake(),
  'sleet': cloud(up) + R1.map(p => streak(...p)).join('') + R2s.map(([x, y]) => star(x - 0.9, y + 2.5)).join(''),
  'hail': cloud(up) + rows((x, y) => dot(x - 0.9, y + 2.5), (x, y) => dot(x - 0.9, y + 2.5), R2s),
};
