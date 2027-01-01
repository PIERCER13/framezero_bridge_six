'use strict';
/*
    FRAMEZERO · BRIDGE
    [PT] Perguntas, pedidos, progresso, dica de tecla e avisos usados pelas resources. Visual: fz_kit (bridge).
    [EN] Prompts, requests, progress, key tips and notices used by the resources. Look: fz_kit (bridge).
*/
const { el, pos, win, titleOf, space, rule, pair, btn, main, field, input, row, line, token, flex, f, mi, p, hints, key, bar, esc, A, on, post } = FZK;
const $ = (id) => document.getElementById(id), ask = $('prompt');
$('hints').innerHTML = '<div id="request" hidden></div>' + pos(570, 742, 460, line(f('<span id="doing"></span>', 20), row(f('<span id="percent"></span>', 20), hints('Esc Cancelar'))) + el('', bar(0, false, ' id="done"'), 'margin-top:10px'), '', '', ' id="working" hidden') + '<div id="tip" hidden></div>' + pos(600, 620, 400, '', '', 'transform:translateY(-100%)', ' id="toasts"');

// Pergunta com resposta escrita
const submit = () => post('prompt:submit', { value: $('answer').value }), cancel = () => post('prompt:cancel');
function openPrompt({ title, placeholder, strings = {} }) {
  ask.innerHTML = win(titleOf(title || strings.promptTitle), null, space + field(input('answer', placeholder || '', 'maxlength="255"'), /ve[ií]culo|carro|vehicle/i.test(title || '') ? 'car' : 'keyboard', '', /nome|name/i.test(title || '') ? 'Nome de exibição' : 'Resposta') + rule + pair(btn(esc(strings.cancel || 'Cancelar'), '', '', A('close')), main(esc(strings.confirm || 'Confirmar'), 'ok', A('yes'))), 552, '', /nome|name/i.test(title || '') ? 'Personalização' : 'Informação');
  ask.hidden = false; setTimeout(() => $('answer')?.focus(), 30);
}
on(ask, { close: cancel, yes: submit });
addEventListener('keydown', (e) => { if (ask.hidden) return; if (e.key === 'Enter' && e.target.id === 'answer') { e.preventDefault(); submit(); } else if (e.key === 'Escape') { e.preventDefault(); cancel(); } });

// Pedido de outro jogador: aceita ou recusa pelas teclas do jogo
function openRequest({ message, timeout, strings = {} }) {
  $('request').innerHTML = pos(1143, 252, 406, el('notice', row(token('user'), flex(f(esc(strings.requestTitle || 'Pedido'), 20) + p(esc(message)))) + space + row(key(esc(strings.acceptKey)), mi(esc(strings.accept)), key(esc(strings.declineKey)), mi(esc(strings.decline))) + bar(100, false, ' id="timer"')));
  $('request').hidden = false;
  const t = $('timer'); t.getBoundingClientRect(); t.style.transitionDuration = `${timeout || 30000}ms`; t.style.width = '0%';
}

// Progresso de uma ação
let frame = 0, hide = 0;
function startProgress({ label, duration }) {
  const box = $('working'), start = performance.now(); clearTimeout(hide); cancelAnimationFrame(frame);
  box.hidden = false; box.classList.remove('cancelled'); $('doing').textContent = label;
  const tick = (now) => { const v = Math.max(0, Math.min(100, ((now - start) / duration) * 100)); $('done').style.width = `${v}%`; $('percent').textContent = `${Math.floor(v)}%`; if (v < 100) frame = requestAnimationFrame(tick); };
  frame = requestAnimationFrame(tick);
}
function stopProgress({ cancelled }) { cancelAnimationFrame(frame); $('working').classList.toggle('cancelled', !!cancelled); hide = setTimeout(() => { $('working').hidden = true; }, cancelled ? 600 : 150); }

// Dica fixa, como "[E] Abrir loja": a tecla entre colchetes vira uma tecla desenhada
function showText(text) { const m = /^\s*\[([^\]]{1,10})\]\s*(.*)$/s.exec(text || ''); $('tip').innerHTML = pos(48, 428, 420, `<span class="targetname" style="display:inline-flex">${m ? key(esc(m[1])) : ''}${f(esc(m ? m[2] : text), 18)}</span>`); $('tip').hidden = false; }
const KINDS = { success: 'ok', error: 'warn', warning: 'warn' };
function notify({ kind, message, duration }) {
  const e = document.createElement('div');
  e.className = 'notice'; e.innerHTML = row(token(KINDS[kind] || 'info'), flex(p(esc(message)))); $('toasts').append(e);
  setTimeout(() => { e.classList.add('out'); setTimeout(() => e.remove(), 260); }, duration || 5000);
}
const handle = { 'prompt:open': openPrompt, 'prompt:close': () => { ask.hidden = true; }, 'request:open': openRequest, 'request:close': () => { $('request').hidden = true; }, 'progress:start': startProgress, 'progress:stop': stopProgress, 'text:show': (d) => showText(d.text), 'text:hide': () => { $('tip').hidden = true; }, notify };
addEventListener('message', ({ data }) => { if (data && Object.hasOwn(handle, data.action)) handle[data.action](data); });
