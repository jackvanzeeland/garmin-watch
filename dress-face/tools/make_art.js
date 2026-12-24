// Makes Black Tie's dial pictures, date font and icon.
// Usage: node make_art.js <jost-latin-400-normal.woff2>
// Needs the npm package @napi-rs/canvas. Jost is under the SIL Open Font License 1.1.
const {createCanvas, GlobalFonts} = require('@napi-rs/canvas');
const fs = require('fs'), path = require('path');
const root = path.join(__dirname, '..'), art = path.join(root, 'resources/drawables'), fonts = path.join(root, 'resources/fonts');
GlobalFonts.registerFromPath(process.argv[2], 'Jost');

const N = 454, C = 227, RAD = Math.PI / 180, SECONDS_Y = 100, DATE_X = 169;
// Deep golds, because pale ones turn white on the bright screen.
const BRIGHT = {light: '#e2b550', dark: '#8a5f1c', barLight: '#e2b550', barDark: '#8a5f1c', width: 5.5, gap: 5};
const DIM = {light: '#a88438', dark: '#664716', barLight: '#82642a', barDark: '#4d3611', width: 4, gap: 4.4};
// Half a hand's outline: [half width, distance from the center], tail to tip.
const HOUR = [[3.4, -22], [11, 22], [0.7, 106]];
const MINUTE = [[2.2, -28], [5.6, 18], [0.6, 201]];
const SECOND = [[1.2, -13], [1.2, 8], [0.6, 41]];

const at = (a, x, r, cy = C) => [C + x * Math.cos(a * RAD) + r * Math.sin(a * RAD), cy + x * Math.sin(a * RAD) - r * Math.cos(a * RAD)];
function poly(x, pts, color) {
    x.fillStyle = color; x.beginPath();
    pts.forEach((p, i) => i ? x.lineTo(...p) : x.moveTo(...p));
    x.closePath(); x.fill();
}
function circle(x, cx, cy, r, color) { x.fillStyle = color; x.beginPath(); x.arc(cx, cy, r, 0, 7); x.fill(); }

// Draws at 8 times the size, then averages down, for clean edges.
function render(w, h, draw, S = 8) {
    const big = createCanvas(w * S, h * S), x = big.getContext('2d');
    x.scale(S, S); draw(x);
    const s = x.getImageData(0, 0, w * S, h * S).data;
    const out = createCanvas(w, h), y = out.getContext('2d'), o = y.createImageData(w, h);
    for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) {
        let r = 0, g = 0, b = 0, a = 0;
        for (let v = 0; v < S; v++) for (let u = 0; u < S; u++) {
            const k = ((j * S + v) * w * S + i * S + u) * 4, al = s[k + 3];
            r += s[k] * al; g += s[k + 1] * al; b += s[k + 2] * al; a += al;
        }
        if (a) o.data.set([r / a, g / a, b / a, a / (S * S)], (j * w + i) * 4);
    }
    y.putImageData(o, 0, 0);
    return out;
}
const save = (c, name) => fs.writeFileSync(path.join(art, name + '.png'), c.toBuffer('image/png'));

// A gold bar with a bright and a dark side.
function bar(x, a, r0, r1, c, off = 0) {
    const w = c.width / 2;
    poly(x, [at(a, off - w, r0), at(a, off - w, r1), at(a, off + w, r1), at(a, off + w, r0)], c.barDark);
    poly(x, [at(a, off - w, r0), at(a, off - w, r1), at(a, off, r1), at(a, off, r0)], c.barLight);
}
function dial(c, bright) {
    return render(N, N, x => {
        x.fillStyle = '#000'; x.fillRect(0, 0, N, N);
        for (let i = 0; i < 12; i++) {
            if (i == 0) { bar(x, 0, 166, 216, c, -c.gap); bar(x, 0, 166, 216, c, c.gap); }
            else if (i == 3 || i == 6) bar(x, i * 30, 194, 216, c);
            else bar(x, i * 30, i % 3 ? 178 : 166, 216, c);
        }
        if (!bright) return;
        for (let i = 0; i < 60; i++) if (i % 5) circle(x, ...at(i * 6, 0, 211), 1.15, '#7a6233');
        const cy = C + SECONDS_Y;
        x.strokeStyle = '#4d3b17'; x.lineWidth = 1.3; x.beginPath(); x.arc(C, cy, 48, 0, 7); x.stroke();
        for (let i = 0; i < 12; i++) {
            x.strokeStyle = '#7a5f2b'; x.lineWidth = i % 3 ? 1.1 : 1.8;
            x.beginPath(); x.moveTo(...at(i * 30, 0, i % 3 ? 43 : 39, cy)); x.lineTo(...at(i * 30, 0, 48, cy)); x.stroke();
        }
    }, 4);
}
const hub = c => render(16, 16, x => { circle(x, 8, 8, 6, c.dark); circle(x, 8, 8, 4.2, c.light); });
const pin = render(8, 8, x => circle(x, 4, 4, 3, '#a37d36'));

fs.mkdirSync(art, {recursive: true});
const names = [];
const keep = (name, c) => { save(c, name); names.push(name); };
for (const [suffix, c] of [['', BRIGHT], ['Dim', DIM]]) {
    keep('Dial' + suffix, dial(c, !suffix));
    keep('Hub' + suffix, hub(c));
}
keep('Pin', pin);

// The icon in the watch's list: the face, made simple.
save(render(65, 65, x => {
    const k = 65 / N; circle(x, 32.5, 32.5, 32, '#000');
    x.save(); x.scale(k, k);
    for (let i = 0; i < 12; i++) bar(x, i * 30, i % 3 ? 180 : 160, 212, {...BRIGHT, width: 14});
    const big = (a, p) => { const l = p.map(q => at(a, -2.2 * q[0], q[1])), r = p.map(q => at(a, 2.2 * q[0], q[1])); poly(x, [...l, ...r.reverse()], BRIGHT.light); };
    big(304, HOUR); big(48, MINUTE); circle(x, C, C, 16, BRIGHT.light);
    x.restore();
}), 'launcher_icon');

fs.writeFileSync(path.join(art, 'drawables.xml'), '<drawables>\n    <bitmap id="LauncherIcon" filename="launcher_icon.png"/>\n'
    + names.map(n => `    <bitmap id="${n}" filename="${n}.png" automaticPalette="false" dithering="none"/>`).join('\n') + '\n</drawables>\n');

// The date's digits as a bitmap font.
const SIZE = 24, digits = '0123456789', m = createCanvas(10, 10).getContext('2d');
m.font = `${SIZE}px Jost`;
const top = 18, tall = 20, lines = [];
const sheet = render(256, 32, x => {
    x.fillStyle = '#000'; x.fillRect(0, 0, 256, 32); x.fillStyle = '#fff'; x.font = `${SIZE}px Jost`;
    [...digits].forEach((d, i) => {
        const adv = m.measureText(d).width;
        x.fillText(d, i * 24 + 4, 2 + top);
        lines.push(`char id=${d.charCodeAt(0)} x=${i * 24 + 2} y=1 width=20 height=${tall + 1} xoffset=-2 yoffset=-1 xadvance=${Math.round(adv + 1)} page=0 chnl=15`);
    });
});
fs.writeFileSync(path.join(fonts, 'DateText.png'), sheet.toBuffer('image/png'));
fs.writeFileSync(path.join(fonts, 'DateText.fnt'), [
    `info face="Jost" size=${SIZE} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=1,1 outline=0`,
    `common lineHeight=${tall} base=${top} scaleW=256 scaleH=32 pages=1 packed=0 alphaChnl=0 redChnl=0 greenChnl=0 blueChnl=0`,
    'page id=0 file="DateText.png"', `chars count=${digits.length}`, ...lines].join('\n') + '\n');
fs.writeFileSync(path.join(fonts, 'fonts.xml'), '<?xml version="1.0" encoding="UTF-8"?>\n<fonts>\n    <font id="DateText" filename="DateText.fnt" antialias="true"/>\n</fonts>\n');

// Where everything sits, for the watch's code.
const shape = p => '[' + p.map(q => `[${q[0]}, ${q[1]}]`).join(', ') + '] as Lang.Array';
fs.writeFileSync(path.join(root, 'source/Art.mc'), `using Toybox.Lang;

// Sizes and centers of the pictures. Written by tools/make_art.js.
module Art {
    const HALF = ${C};
    const HUB = 8;
    const PIN = 4;
    const DATE_X = ${DATE_X};
    const DATE_Y = ${8 - top};
    // Half of each hand's outline: [half width, distance from the center], tail to tip
    const HOUR = ${shape(HOUR)};
    const MINUTE = ${shape(MINUTE)};
    const SECOND = ${shape(SECOND)};
}
`);
