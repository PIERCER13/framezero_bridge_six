'use strict';
/*
    FRAMEZERO · KIT REMASTER
    [PT] Ícones e componentes usados por todas as interfaces (window.FZK).
         São os mesmos componentes do Preview-Framezero, versão Remaster, com botões e campos reais.
         Carregue depois do fz_kit.css e antes do script da página.
    [EN] Icons and components shared by every interface (window.FZK).
         Same components as Preview-Framezero, Remaster version, with real buttons and fields.
*/
(() => {
  const paths = {
arrow:'M4 12h16m-6-6 6 6-6 6',back:'M20 12H4m6 6-6-6 6-6',right:'m9 6 6 6-6 6',down:'m6 9 6 6 6-6',up:'m6 15 6-6 6 6',cancel:'m6 6 12 12M6 18 18 6',plus:'M4 12h16M12 4v16',minus:'M5 12h14',ok:'m4 12 5 5 11-11',enter:'M20 5v9H4m5 5-5-5 5-5',
search:'M17 10a7 7 0 1 1-14 0 7 7 0 1 1 14 0Zm3.5 10.5-5.5-5.5',filter:'M3 6h5m4 0h9M3 17h10m4 0h4M10 3v6m5 5v6',star:'m12 2 3 6.5 7 .8-5.2 5 1.5 7-6.3-3.5-6.3 3.5 1.5-7-5.2-5 7-.8Z',
pin:'M20 10q0 5-8 12-8-7-8-12a8 8 0 1 1 16 0Zm-5 0a3 3 0 1 1-6 0 3 3 0 1 1 6 0Z',
nav:'M12 2 3 21l9-4 9 4Z',map:'M2 6 9 3l6 3 7-3v15l-7 3-6-3-7 3ZM9 3v15m6-12v15',
garage:'M2 21V8l10-6 10 6v13M6 21V10h12v11M6 14h12M6 18h12',
car:'M2 17v-5l3-2 2-5h10l2 5 3 2v5zm3-7h14M5 14h2m10 0h2M5 17v3m14-3v3',
wheel:'M22 12a10 10 0 1 1-20 0 10 10 0 0 1 20 0ZM3 11q9-4 18 0m-17 2q6 0 7 8m9-8q-6 0-7 8m-1-9v1',
fuel:'M3 21h11M5 21V3h8v18M5 10h8m0 4h2q2 0 2 2v1q0 3 2 3t2-3V8l-4-4m1 2v4h3',
speed:'M3 18a10 10 0 1 1 18 0H3Zm9-5 5-6M6 13h1m0-5 1 1m4-4v1m5 7h1',
wrench:'M21 6a6 6 0 0 1-7 8L6 22l-4-4 8-8a6 6 0 0 1 8-7l-4 4 3 3Z',
motor:'M2 10v8m0-4h3m0-5h3l2-3h6l3 3v2h3v7h-4l-2 2h-6l-3-3H5zM10 3h6m-3 0v3',
key:'M16 2a6 6 0 0 1 0 12l-2-.3L11 17H8v3H5v2H2v-5l8-8A6 6 0 0 1 16 2ZM17 7v.3',
clock:'M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0ZM12 6v6l4 2',
shield:'m12 2 9 4v5Q20 18 12 22 4 18 3 11V6zM8 12l3 3 5-6',
heart:'M12 21 4 13C-3 6 7-1 12 6c5-7 15 0 8 7Z',
water:'M12 2Q5 11 5 15a7 7 0 1 0 14 0q0-4-7-13ZM9 15q0 2 2 3',
food:'M4 2v7h6V2M7 2v20m12 0V2q-6 2-4 12h4',
mic:'M9 5a3 3 0 1 1 6 0v7a3 3 0 1 1-6 0zM5 10v2a7 7 0 1 0 14 0v-2m-7 9v3',
signal:'M4 20v-3m5 3v-8m5 8V7m5 13V3',battery:'M2 6h18v12H2zm20 4v4M5 9h12v6H5z',
user:'M17 8a5 5 0 1 1-10 0 5 5 0 1 1 10 0ZM4 21q0-5 6-5h4q6 0 6 5',
users:'M14 8a4 4 0 1 1-8 0 4 4 0 1 1 8 0ZM2 21q0-6 6-6h4q6 0 6 6M17 5q5 3 0 6m2 4q4 1 3 6',
phone:'M3 3h5l2 5-3 3q2 4 6 6l3-3 5 2v5Q5 22 3 3Z',
msg:'M3 4h18v13H9l-6 4zM7 9h10M7 13h6',
mail:'M2 5h20v14H2ZM2 5l10 8 10-8',
send:'M22 2 2 10l9 3 3 9ZM11 13 22 2',
shop:'M5 7h14l2 14H3Zm4 3V5a3 3 0 0 1 6 0v5',
bag:'M4 21V9q0-4 5-4h6q5 0 5 4v12zM9 5V2h6v3M8 21v-8h8v8M9 9h6',
box:'M3 7 12 2l9 5v10l-9 5-9-5zm0 0 9 5 9-5m-9 5v10M7 5l9 5',
bank:'M2 9 12 2l10 7zM3 21h18M6 12v6m6-6v6m6-6v6',
cash:'M2 5h20v14H2zM15 12a3 3 0 1 1-6 0 3 3 0 1 1 6 0ZM5 11v2m14-2v2',
card:'M2 5h20v14H2zM3 10h18M6 15h4',
bill:'M5 2l3 2 4-2 4 2 3-2v20l-3-2-4 2-4-2-3 2ZM9 9h6m-6 5h4',
swap:'M3 8h18m-5-5 5 5-5 5m5 3H3m5-5-5 5 5 5',
receive:'M18 6 6 18M6 7v11h11',pay:'M6 18 18 6M7 6h11v11',
house:'M2 11 12 2l10 9M5 9v12h5v-7h4v7h5V9',
lock:'M5 10h14v11H5zm3 0V6a4 4 0 1 1 8 0v4m-4 5v2',
unlock:'M5 10h14v11H5zm3 0V6a4 4 0 1 1 8 0m-4 9v2',
eye:'M2 12q10-15 20 0-10 15-20 0ZM15 12a3 3 0 1 1-6 0 3 3 0 1 1 6 0Z',
camera:'M2 7h5l2-3h6l2 3h5v13H2ZM16 13a4 4 0 1 1-8 0 4 4 0 1 1 8 0Z',
focus:'M3 9V3h6m6 0h6v6m0 6v6h-6m-6 0H3v-6M8 12h8m-4-4v8',
grid:'M3 3h7v7H3zm11 0h7v7h-7zM3 14h7v7H3zm11 0h7v7h-7z',
info:'M22 12a10 10 0 1 1-20 0 10 10 0 1 1 20 0ZM12 11v6m0-10v.3',
audio:'M3 12v1m4-6v10m5-14v18m5-13v8m4-6v4',
music:'M9 17V5l12-3v13m-12 2a3 3 0 1 1-6 0 3 3 0 1 1 6 0Zm12-2a3 3 0 1 1-6 0 3 3 0 1 1 6 0Z',
play:'M6 3 21 12 6 21Z',pause:'M8 5v14m8-14v14',
radio:'M6 21V8h12v13zM8 8V2m6 6V5h2v3m-7 4h6m-6 4h2',
sun:'M17 12a5 5 0 1 1-10 0 5 5 0 1 1 10 0ZM12 2v2m0 16v2M2 12h2m16 0h2M5 5l1 1m12 12 1 1m0-14-1 1M6 18l-1 1',
warn:'M2 21 12 3l10 18Zm10-11v5m0 3v.3',pulse:'M1 12h6l3-9 4 18 3-9h6',
case:'M2 7h20v14H2zm6 0V3h8v4M2 12q10 4 20 0m-10 1v3',
shirt:'M8 3q4 6 8 0l6 4-3 5-2-1v10H7V11l-2 1-3-5Z',
radioactive:'M12 4v16M4 12h16M19 12a7 7 0 1 1-14 0 7 7 0 1 1 14 0Z',
keyboard:'M2 5h20v14H2zM6 9h.5m3 0h.5m3 0h.5m3 0h.5M7 15h10',
exit:'M10 3H4v18h6m-1-9h13m-5-5 5 5-5 5',
flag:'M5 22V3q4-2 8 0t8 0v10q-4 2-8 0t-8 0',
trophy:'M7 3h10v7a5 5 0 1 1-10 0ZM7 5H3q0 6 4 6m10-6h4q0 6-4 6m-5 4v5m-5 1h10',
calendar:'M3 5h18v16H3ZM7 2v5m10-5v5M3 10h18M7 14h3m4 0h3m-10 3h3',
bolt:'M14 2 4 14h6l-1 8 11-13h-7Z',
bell:'M4 18h16l-2-4V9a6 6 0 1 0-12 0v5zM10 21h4',
gem:'m2 9 5-6h10l5 6-10 12Zm0 0h20M12 3 8 9l4 12 4-12-4-6',
tag:'M3 3h10l9 9-10 10-9-9Zm5 5h.5',cross:'M9 3h6v6h6v6h-6v6H9v-6H3V9h6Z',
rotate:'M3 4v6h6M3 10A9 9 0 1 1 5 18',list:'M8 6h13M8 12h13M8 18h13M3 6h.2M3 12h.2M3 18h.2',
leaf:'M21 3Q2 2 4 15c1 7 16 9 17-12ZM3 21 15 9',
delete:'M3 6h18M6 6l1 15h10l1-15m-9 0V3h6v3m-5 4v7m4-7v7',
layers:'m2 8 10-5 10 5-10 5ZM2 12l10 5 10-5M2 16l10 5 10-5'};
  paths.left = 'm15 6-6 6 6 6';

  const WEB = (name) => `https://cfx-nui-framezero_${name}/web/`;
  const ART = WEB('bridge') + 'art/';
  const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  const ic = (k, w = 20) => `<svg class="ic" width="${w}" height="${w}" viewBox="0 0 24 24" aria-hidden="true"><path d="${paths[k] || paths.info}"/></svg>`;
  const fmt = (n) => '$' + Number(n || 0).toLocaleString('pt-BR');
  const num = (i) => String(i).padStart(2, '0');
  // A('comando', valor) marca um elemento clicável; on(root, { comando: fn }) recebe o clique.
  const A = (a, v) => ` data-a="${a}"` + (v === undefined ? '' : ` data-v="${esc(v)}"`);

  const el = (cls, text = '', style = '', attrs = '') => `<div class="${cls}"${style ? ` style="${style.replaceAll('"', '&quot;')}"` : ''}${attrs}>${text}</div>`;
  // Mantém as medidas do desenho em 16:9 e ancora no centro ou à direita em telas mais largas.
  const pos = (x, y, w, html, cls = '', more = '', attrs = '') => {
    const mid = x + w / 2;
    const h = mid > 560 && mid < 1040 ? `left:calc(50% + ${x - 800}px)` : mid >= 1040 ? `right:${1600 - x - w}px` : `left:${x}px`;
    return el(cls, html, `position:absolute;${h};top:${y}px;width:${w}px;${more}`, attrs);
  };
  const row = (...l) => el('row', l.join('')), line = (...l) => el('line', l.join('')), stack = (...l) => el('stack', l.join(''));
  const flex = (t) => el('flex', t), end = (t) => el('end', t);
  const f = (t, s = 24, attrs = '') => el('f', t, `font-size:${s}px`, attrs);
  const h = (t) => f(t, 32), p = (t) => el('muted', t), mi = (t, attrs = '') => el('micro', t, '', attrs), key = (t) => el('key', t);
  const token = (i, w = 21) => el('token', ic(i, w));
  const mark = '<i class="mark"></i>', rule = '<hr>', space = '<div class="space"></div>', logo = '<span class="logo">Framezero</span>';
  const cap = (s, t = '') => el('cap', s + (t !== '' ? `<span>${t}</span>` : ''));
  const tag = (s, on = false, attrs = '') => el('tag' + (on ? ' white' : ''), s, '', attrs);
  const title = (a, b) => `<h1 class="title">${a ? a + ' ' : ''}<span class="ribbon">${b}</span></h1>`;
  const brand = (k = 'Leonida') => el('brandline', logo + mi(k));
  const heading = (a, b, k) => el('top', brand(k) + title(a, b));
  // Divide um nome livre em duas partes para a última palavra entrar na tarja.
  const titleOf = (name) => { const w = String(name || '').trim().split(/\s+/); const last = w.pop() || ''; return title(esc(w.join(' ')), esc(last)); };
  // "Esc Fechar|F1 Ajuda": Esc vira o comando close e F1 abre o guia. "_" junta palavras na mesma tecla.
  const hints = (s = 'Esc Fechar') => el('keyset', s.split('|').map((t) => {
    const [k, ...text] = t.split(' ');
    const attrs = k === 'Esc' ? A('close') : k === 'F1' ? ' data-fz-help' : '';
    return el('hint', key(k.replaceAll('_', ' ')) + text.join(' '), '', attrs);
  }).join(''));
  const bottom = (a = '', b = 'F1 Ajuda|Esc Fechar') => el('bottom', `<div>${a}</div>` + (b ? hints(b) : ''));
  const bar = (v, split = false, attrs = '') => el('bar' + (split ? ' split' : ''), `<i${attrs} style="width:${Math.max(0, Math.min(100, Number(v) || 0))}%"></i>`);
  const stat = (a, b, attrs = '') => el('stat', `<small>${a}</small><b${attrs}>${b}</b>`), stats = (...xs) => el('statrow', xs.map((t) => stat(...t)).join(''));
  const lead = (icn) => (icn ? (icn[0] === '_' ? key(icn.slice(1)) : ic(icn, 18)) : '');
  const btn = (s, icn = '', cls = '', attrs = '') => `<button type="button" class="btn ${cls}"${attrs}>${lead(icn)}${s}</button>`;
  const main = (s, i = '_Enter', attrs = '') => btn(s, i, 'primary', attrs), sm = (t, i = '', attrs = '') => btn(t, i, 'small', attrs);
  const pair = (...ls) => el('pair', ls.join(''));
  const field = (s, i = '', e = '', lab = '', cls = '') => el('field' + (lab ? ' lab' : '') + (cls ? ' ' + cls : ''), (i ? ic(i, 18) : '') + flex((lab ? `<label>${lab}</label>` : '') + s) + (e ? (paths[e] ? ic(e, 17) : e) : ''));
  const input = (id, ph = '', attrs = '') => `<input id="${id}" placeholder="${esc(ph)}" autocomplete="off" spellcheck="false"${attrs ? ' ' + attrs : ''}>`;
  const select = (id, opts, cur) => `<select id="${id}">${opts.map((o) => { const [v, t] = Array.isArray(o) ? o : [o, o]; return `<option value="${esc(v)}"${String(v) === String(cur) ? ' selected' : ''}>${esc(t)}</option>`; }).join('')}</select>`;
  const search = (id, ph) => field(input(id, ph, 'type="search"'), 'search', 'filter');
  const list = (s) => (Array.isArray(s) ? s : s.split('|'));
  const tabs = (s, n = 0, a = 'tab') => el('tabline', list(s).map((t, i) => `<button type="button" class="tab${n === i ? ' on' : ''}"${A(a, i)}>${t}</button>`).join(''));
  const chips = (s, n = 0, a = '') => el('stepper', list(s).map((t, i) => `<button type="button" class="tabchip${i === n ? ' on' : ''}"${a ? A(a, i) : ''}>${t}</button>`).join(''));
  // nav: [ícone ou texto, nome, descrição, extra, atributos]
  const nav = (arr, n = 0) => arr.map(([i, name, sub, extra, attrs], j) => el('navitem' + (j === n ? ' on' : ''), (i ? (paths[i] ? token(i, 21) : i) : '') + flex(name + (sub ? `<small>${sub}</small>` : '')) + (extra || ic('right', 17)), '', attrs || '')).join('');
  const rail = (i, t, sub = '', extra = '', cls = '', attrs = '') => el('rail ' + cls, (i ? (paths[i] ? token(i) : i) : '') + flex(`<strong>${t}</strong>` + (sub ? p(sub) : '')) + extra, '', attrs);
  const frame = (s, cls = '') => el('frame ' + cls, s), tile = (s, on = false, attrs = '') => el('tile' + (on ? ' pick' : ''), s, '', attrs);
  const grid = (n, arr, gap = 8) => el('grid', arr.join(''), `grid-template-columns:repeat(${n},minmax(0,1fr));gap:${gap}px`);
  const split = (a, b, ratio = '1.1fr 1fr', gap = 26) => el('splitter', el('', a) + el('', b), `grid-template-columns:${ratio};gap:${gap}px`);
  const win = (a, b, stuff, width = 930, info = '', cat = 'Leonida', cmds = 'Esc Fechar') => el('window', line(el('', brand(cat) + (b === null ? a : title(a, b))), row(info, hints(cmds))) + space + stuff, `width:${width}px`);
  const side = (a, b, contents, k = 'Leonida', w = 425, left = '') => heading(a, b, k) + pos(58, 181, w, contents, 'frame') + bottom(left);
  const scroll = (max, html, attrs = '') => el('scroll', html, `max-height:${max}px`, attrs);
  const range = (name, val, v, attrs = '') => el('range', line(`<b>${name}</b>`, f(val, 19)) + (attrs ? `<input type="range" class="slider" style="--v:${v}%" ${attrs}>` : bar(v)));
  const sw = (yes = true, attrs = '') => `<button type="button" class="switch${yes ? ' yes' : ''}" aria-pressed="${!!yes}"${attrs}></button>`;
  const img = (name) => `<img class="thing" src="${/^(https?:|\.|\/)/.test(name) ? esc(name) : WEB('inventory') + 'images/' + esc(name) + '.png'}" alt="" onerror="this.style.visibility='hidden'">`;
  const note = (t) => el('empty-note', t);
  const modules = (arr, content, w = 229, n = 0) => split(el('', nav(arr, n)), el('', content), w + 'px 1fr', 26);

  // Desenhos de veículos: folha 1 (2 x 3), 2 e 3 (3 x 4)
  const sprite = (sheet, i, w = 95, base = ART) => { const one = sheet === 1; return el('auto', '', `width:${w}px;height:${w * 0.448}px;background-image:url("${base}cars${one ? '' : sheet}.webp");background-size:${one ? '200% 300%' : '300% 400%'};background-position:${one ? i % 2 * 100 : i % 3 * 50}% ${one ? Math.floor(i / 2) * 50 : Math.floor(i / 3) * 33.33}%`); };

  // Desenho do veículo pelo modelo; sem desenho, mostra o ícone de carro.
  const SHEET1 = ['phoenix', 'cheetah2', 'comet7', 'baller8', 'dominator9', 'carbonrs'];
  const SHEET23 = ['coquette4', 'carbonizzare', 'banshee', 'coquette', 'cometretro', 'buffalo6', 'blista2', 'dominator7', 'dominator', 'buccaneer', 'deviant', 'animus', 'crake', 'asterope2', 'chavosxs', 'astron', 'cavalcade3', 'caracara4x4', 'aleutian', 'cliffhanger', 'avarus', 'blazer4'];
  const carArt = (v, w = 95) => {
    const m = typeof v === 'string' ? v : v?.model, a = SHEET1.indexOf(m), b = SHEET23.indexOf(m), base = ART;
    if (m === 'dominator9' || m === 'caracara4x4') return el('auto', '', `width:${w}px;height:${w * 0.448}px;background-image:url("${base}dodge.webp");background-size:100% auto;background-position:50% ${m === 'dominator9' ? 0 : 100}%`);
    if (b >= 12) { const [s, e] = [[0, 245], [245, 475], [475, 733], [733, 992]][Math.floor((b - 12) / 3)]; return el('auto', '', `width:${w}px;height:${w * 0.448}px;background-image:url("${base}cars3.webp");background-size:300% ${99200 / (e - s)}%;background-position:${(b % 3) * 50}% ${(s / (992 - e + s)) * 100}%`); }
    if (b >= 0) return sprite(2, b, w);
    if (a >= 0) return sprite(1, a, w);
    return el('noauto', ic('car', Math.max(24, w * 0.3)), `width:${w}px;height:${w * 0.448}px;display:grid;place-items:center;flex:none;opacity:.55`);
  };

  // Converte coordenadas do jogo em % da imagem leonida_map (3400 x 4400)
  const MAP = { minX: -12295.3, maxX: 5125.5, minY: -10250.4, maxY: 12298.6 };
  const toMap = (x, y) => ({ x: Math.max(0, Math.min(100, ((x - MAP.minX) / (MAP.maxX - MAP.minX)) * 100)), y: Math.max(0, Math.min(100, ((MAP.maxY - y) / (MAP.maxY - MAP.minY)) * 100)) });
  const fromMap = (px, py) => ({ x: MAP.minX + (px / 100) * (MAP.maxX - MAP.minX), y: MAP.maxY - (py / 100) * (MAP.maxY - MAP.minY) });

  // Mapa de Leonida. marks: [x%, y%, nome, ícone, atributos]
  const mapArt = (marks, sel, x = 389, y = -302, w = 1140, attrs = '') => pos(x, y, w, el('world', '', `background-image:url("${ART}leonida_map.webp")`) + el('mesh') +
    marks.map(([lx, ty, t, i, at], j) => el('spot' + (j === sel ? ' active' : ''), el('ring', ic(i || 'pin', j === sel ? 23 : 18)) + el('locator', f(t, 17)), `left:${lx}%;top:${ty}%`, at || '')).join(''), 'mapview', '', attrs);

  const radial = (slots, [x, y, sz], center, selected, hubAttrs = '') => {
    const step = 360 / slots.length;
    return pos(x, y, sz, slots.map(({ pic, label, image, attrs = '', off }, i) => {
      const theta = (step * i - 90) * Math.PI / 180, half = step * Math.PI / 360 - 0.011;
      const pt = (a, b) => [50 + Math.cos(theta + a) * b, 50 + Math.sin(theta + a) * b].map((n) => n + '%').join(' ');
      const pts = [pt(-half, 49), pt(0, 49), pt(half, 49), pt(half, 23), pt(0, 23), pt(-half, 23)], lit = i === selected ? ' light' : '';
      return el('wedge' + lit, '', `clip-path:polygon(${pts.join(',')})`, attrs) + el('wlabel' + lit, (image ? img(image) : ic(pic, slots.length > 9 ? 24 : 30)) + f(label, slots.length > 9 ? 16 : 18), `pointer-events:none;${off ? 'opacity:.45;' : ''}left:${50 + Math.cos(theta) * 35}%;top:${50 + Math.sin(theta) * 35}%`);
    }).join('') + el('hub', center, '', hubAttrs), 'wheel', `height:${sz}px`);
  };
  const dial = (pct, size, mid) => el('dial', `<svg viewBox="0 0 100 100" style="width:100%;height:100%;transform:rotate(135deg)"><circle r="45" cx="50" cy="50" pathLength="100" fill="none" stroke="#ffffff35" stroke-width="3" stroke-dasharray="75 100"/><circle class="dial-on" r="45" cx="50" cy="50" pathLength="100" fill="none" stroke="white" stroke-width="3" stroke-dasharray="${pct * 0.75} 100"/><circle r="40" cx="50" cy="50" pathLength="100" fill="none" stroke="#fffb" stroke-width="1.6" stroke-dasharray=".25 2"/></svg>` + el('mid', mid), `width:${size}px;height:${size}px`);

  // Troca o conteúdo preservando o que o jogador digitou, o foco e a rolagem (elementos com id).
  // Enquanto o botão do mouse está apertado a tela espera: trocar o elemento no meio perderia o clique.
  const waiting = new Map(); let pressed = null;
  const release = () => { pressed = null; for (const [r, html] of [...waiting]) { waiting.delete(r); paint(r, html); } };
  addEventListener('mousedown', (e) => { pressed = e.target; }, true);
  addEventListener('click', () => { pressed = null; }, true);
  addEventListener('mouseup', () => setTimeout(release), true);
  addEventListener('mousemove', (e) => { if (pressed && !e.buttons) release(); }, true);
  function paint(root, html) {
    if (pressed && !root.hidden && root.contains(pressed)) return void waiting.set(root, html);
    waiting.delete(root);
    const keep = [...root.querySelectorAll('input[id],textarea[id],select[id]')].map((e) => [e.id, e.value]);
    const scr = [...root.querySelectorAll('.scroll')].map((e) => e.scrollTop);
    const act = root.contains(document.activeElement) ? document.activeElement : null;
    const id = act && act.id; let s = null;
    try { s = id && [act.selectionStart, act.selectionEnd]; } catch {}
    root.innerHTML = html;
    for (const [k, v] of keep) { const e = root.querySelector('#' + CSS.escape(k)); if (e && !e.hasAttribute('data-live') && e.value !== v) { if (e.tagName !== 'SELECT' || [...e.options].some((o) => o.value === v)) e.value = v; } }
    root.querySelectorAll('.scroll').forEach((e, i) => { if (scr[i]) e.scrollTop = scr[i]; });
    if (id) { const e = root.querySelector('#' + CSS.escape(id)); if (e) { e.focus({ preventScroll: true }); try { if (s && s[0] != null) e.setSelectionRange(s[0], s[1]); } catch {} } }
  }
  function on(root, map, menu = {}) {
    root.addEventListener('click', (e) => {
      const t = e.target.closest('[data-a]');
      if (!t || !root.contains(t) || t.disabled || t.classList.contains('off')) return;
      const fn = map[t.dataset.a]; if (fn) fn(t.dataset.v, t, e);
    });
    root.addEventListener('contextmenu', (e) => { e.preventDefault(); const t = e.target.closest('[data-a]'); const fn = t && menu[t.dataset.a]; if (fn) fn(t.dataset.v, t, e); });
    root.addEventListener('input', (e) => { if (e.target.matches('input.slider')) { const r = e.target; r.style.setProperty('--v', ((r.value - r.min) / ((r.max - r.min) || 1)) * 100 + '%'); } });
  }
  // Aviso curto no rodapé da tela.
  let toastTimer = 0;
  function toast(text, icon = 'info') {
    if (!text) return;
    let box = document.getElementById('fzk-toast');
    if (!box) { box = document.createElement('div'); box.id = 'fzk-toast'; box.className = 'fzk'; document.body.append(box); }
    box.innerHTML = pos(600, 752, 400, el('notice', row(token(icon), flex(`<span style="font-size:15px">${esc(text)}</span>`))), '', '', ' role="status"');
    box.hidden = false; clearTimeout(toastTimer); toastTimer = setTimeout(() => { box.hidden = true; }, 2800);
  }
  // Confirmação: ask({ title: ['Resgatar', 'veículo'], text, body, yes, icon }, () => ...). Enter confirma e Esc cancela.
  let asking = null;
  function unask() { if (asking) { asking.remove(); asking = null; } }
  function ask(o, done) {
    unask();
    const box = asking = document.createElement('div');
    box.className = 'fzk ask'; box.setAttribute('role', 'dialog');
    box.innerHTML = win(o.title[0], o.title[1], (o.text ? p(o.text) : '') + (o.body ? space + o.body : '') + rule + pair(btn('Cancelar', '', '', A('close')), main(o.yes || 'Confirmar', o.icon || 'ok', A('yes'))), 552, '', o.kicker || 'Confirmação');
    document.body.append(box);
    on(box, { close: unask, yes: () => { const v = Object.fromEntries([...box.querySelectorAll('input[id],select[id],textarea[id]')].map((e) => [e.id, e.value])); if (o.check && !o.check(v)) return; unask(); done(v); } });
    (box.querySelector('input,select,textarea') || box.querySelector('[data-a="yes"]')).focus();
  }
  addEventListener('keydown', (e) => {
    if (!asking) return;
    e.stopImmediatePropagation();
    if (e.key === 'Escape') { e.preventDefault(); unask(); }
    else if (e.key === 'Enter' && !e.target.matches('textarea,[data-a="close"]')) { e.preventDefault(); asking.querySelector('[data-a="yes"]').click(); }
  }, true);

  // Arrastar e aproximar um mapa: const map = pan(root, '.mapview'); chame map.apply() depois de cada paint.
  function pan(root, sel, max = 4) {
    let s = 1, x = 0, y = 0, hold = null, moved = false;
    const apply = () => { const e = root.querySelector(sel); if (e) { e.style.transformOrigin = '0 0'; e.style.transform = `translate(${x}px,${y}px) scale(${s})`; e.style.setProperty('--inv', 1 / s); } };
    const at = (e) => { const el = root.querySelector(sel), k = el.getBoundingClientRect().width / el.offsetWidth / s, b = el.parentElement.getBoundingClientRect(); return [(e.clientX - b.left) / k - el.offsetLeft, (e.clientY - b.top) / k - el.offsetTop, k]; };
    const zoom = (f, px, py) => { const n = Math.max(1, Math.min(max, s * f)); x = px - (px - x) * n / s; y = py - (py - y) * n / s; s = n; if (s === 1 && f < 1) x = y = 0; apply(); };
    root.addEventListener('wheel', (e) => { if (!e.target.closest(sel)) return; e.preventDefault(); const [a, b] = at(e); zoom(e.deltaY < 0 ? 1.2 : 1 / 1.2, a, b); }, { passive: false });
    root.addEventListener('mousedown', (e) => { if (e.button || !e.target.closest(sel)) return; const [, , k] = at(e); hold = [e.clientX, e.clientY, x, y, k]; moved = false; });
    addEventListener('mousemove', (e) => { if (!hold) return; const a = e.clientX - hold[0], b = e.clientY - hold[1]; if (Math.abs(a) + Math.abs(b) > 4) moved = true; if (moved) { x = hold[2] + a / hold[4]; y = hold[3] + b / hold[4]; apply(); } });
    addEventListener('mouseup', () => { hold = null; });
    root.addEventListener('click', (e) => { if (moved && e.target.closest(sel)) { e.stopPropagation(); e.preventDefault(); } moved = false; }, true);
    return { apply, zoom: (f) => { const e = root.querySelector(sel); zoom(f, e.offsetWidth / 2, e.offsetHeight / 2); }, reset: () => { s = 1; x = y = 0; apply(); }, center: (px, py, w, h) => { const e = root.querySelector(sel); s = Math.max(s, 2); x = w / 2 - e.offsetLeft - (px / 100) * e.offsetWidth * s; y = h / 2 - e.offsetTop - (py / 100) * e.offsetHeight * s; apply(); } };
  }

  const res = () => (typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'framezero_' + (document.documentElement.dataset.fzV2 || ''));
  const post = (ep, body = {}) => fetch(`https://${res()}/${ep}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) }).catch(() => {});
  const typing = () => /^(INPUT|TEXTAREA|SELECT)$/.test(document.activeElement?.tagName || '') && document.activeElement.type !== 'range';

  function fit() { document.documentElement.style.setProperty('--fzs', Math.min(innerWidth / 1600, innerHeight / 900) || 1); }
  addEventListener('resize', fit); fit();

  window.FZK = { paths, WEB, ART, esc, ic, fmt, num, A, el, pos, row, line, stack, flex, end, f, h, p, mi, key, token, mark, rule, space, logo, cap, tag, title, titleOf, brand, heading, hints, bottom, bar, stat, stats, btn, main, sm, pair, field, input, select, search, tabs, chips, nav, rail, frame, tile, grid, split, win, side, scroll, range, sw, img, note, modules, sprite, carArt, toMap, fromMap, mapArt, radial, dial, paint, on, pan, toast, ask, unask, asking: () => !!asking, post, typing, fit };
})();
