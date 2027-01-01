'use strict';
/*
    FRAMEZERO BRIDGE
    [PT] Pergunta, pedido, progresso, dica de tecla, aviso e cópia de texto da tela reserva.
    [EN] Prompt, request, progress, key tip, notice and text copy of the fallback screen.
*/
const $ = (q) => document.querySelector(q), all = (q) => document.querySelectorAll(q);
const post = (name, body = {}) => fetch(`https://${GetParentResourceName()}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) }).catch(() => {});
const fit = () => document.documentElement.style.setProperty('--s', Math.min(innerWidth / 1600, innerHeight / 900) || 1);
addEventListener('resize', fit); fit();

// Pergunta com resposta escrita / Prompt with a typed answer
const ask = $('#prompt'), answer = $('#answer');
function openPrompt({ title, placeholder, strings = {} }) {
  $('#prompt h1').textContent = title || strings.promptTitle || '';
  $('#prompt .no').textContent = strings.cancel || 'Cancelar';
  $('#prompt .yes').textContent = strings.confirm || 'Confirmar';
  answer.value = ''; answer.placeholder = placeholder || '';
  ask.hidden = false; setTimeout(() => answer.focus(), 30);
}
ask.addEventListener('submit', (e) => { e.preventDefault(); post('prompt:submit', { value: answer.value }); });
$('#prompt .no').addEventListener('click', () => post('prompt:cancel'));
addEventListener('keydown', (e) => { if (!ask.hidden && e.key === 'Escape') { e.preventDefault(); post('prompt:cancel'); } });

// Pedido de outro jogador: aceita ou recusa pelas teclas do jogo
// Request from another player: accepted or declined with the game keys
function openRequest({ message, timeout, strings = {} }) {
  const [yes, no] = all('#request kbd'), [yesText, noText] = all('#request small'), time = $('#request i');
  $('#request b').textContent = strings.requestTitle || 'Pedido';
  $('#request p').textContent = message || '';
  yes.textContent = strings.acceptKey || ''; yesText.textContent = strings.accept || '';
  no.textContent = strings.declineKey || ''; noText.textContent = strings.decline || '';
  time.style.transitionDuration = '0s'; time.style.width = '100%';
  $('#request').hidden = false; time.getBoundingClientRect();
  time.style.transitionDuration = `${timeout || 30000}ms`; time.style.width = '0%';
}

// Progresso de uma ação / Progress of an action
let frame = 0, hide = 0;
function startProgress({ label, duration }) {
  const box = $('#working'), [name, percent] = all('#working b'), fill = $('#working i'), start = performance.now();
  clearTimeout(hide); cancelAnimationFrame(frame);
  box.hidden = false; box.classList.remove('cancelled'); name.textContent = label || '';
  const tick = (now) => {
    const v = Math.max(0, Math.min(100, ((now - start) / (duration || 1)) * 100));
    fill.style.width = `${v}%`; percent.textContent = `${Math.floor(v)}%`;
    if (v < 100) frame = requestAnimationFrame(tick);
  };
  frame = requestAnimationFrame(tick);
}
function stopProgress({ cancelled }) {
  cancelAnimationFrame(frame); $('#working').classList.toggle('cancelled', !!cancelled);
  hide = setTimeout(() => { $('#working').hidden = true; }, cancelled ? 600 : 150);
}

// Dica fixa, como "[E] Abrir loja": a tecla entre colchetes vira uma tecla desenhada
// Fixed tip such as "[E] Open shop": the key in brackets is drawn as a key
function showText({ text }) {
  const m = /^\s*\[([^\]]{1,10})\]\s*(.*)$/s.exec(text || ''), key = $('#tip kbd');
  key.hidden = !m; key.textContent = m ? m[1] : ''; $('#tip b').textContent = m ? m[2] : text || '';
  $('#tip').hidden = false;
}

function notify({ kind, message, duration }) {
  const e = document.createElement('p');
  e.className = `box ${['success', 'error', 'warning'].includes(kind) ? kind : 'info'}`; e.textContent = message || '';
  $('#toasts').append(e);
  setTimeout(() => { e.classList.add('out'); setTimeout(() => e.remove(), 260); }, duration || 5000);
}

function copyText({ text }) {
  const area = document.createElement('textarea');
  area.value = text || ''; document.body.append(area); area.select(); document.execCommand('copy'); area.remove();
}

const actions = {
  'prompt:open': openPrompt, 'prompt:close': () => { ask.hidden = true; },
  'request:open': openRequest, 'request:close': () => { $('#request').hidden = true; },
  'progress:start': startProgress, 'progress:stop': stopProgress,
  'text:show': showText, 'text:hide': () => { $('#tip').hidden = true; },
  'clipboard:copy': copyText, notify,
};
addEventListener('message', ({ data }) => { if (data && Object.hasOwn(actions, data.action)) actions[data.action](data); });
