'use strict';
/*
    FRAMEZERO GUIDE
    [PT] Ajuda da tela (F1) e menu das caixas de seleção, usados por todas as interfaces.
         Os textos ficam em GUIDES, pelo nome da resource sem "framezero_". Visual: fz_kit.
    [EN] Screen help (F1) and the select box menu shared by every interface.
         Texts live in GUIDES, keyed by resource name without "framezero_". Look: fz_kit.
*/
(() => {
  if (window.__FZ_GUIDE_INIT__) return;
  window.__FZ_GUIDE_INIT__ = true;

  // Menu das caixas de seleção (<select>)
  // No CEF offscreen do ZexM, popups nativos de <select> do SO nao abrem.
  // Este motor substitui o popup nativo por um menu DOM flutuante no padrao
  // Framezero para TODAS as NUIs automaticamente, disparando input/change reais.
  (() => {
    if (window.__FZ_SELECT_FIX__) return;
    window.__FZ_SELECT_FIX__ = true;

    const style = document.createElement('style');
    style.id = 'fz-select-fix-css';
    style.textContent = `
      #fz-select-menu { position: fixed; z-index: 2147483640; min-width: 140px; max-height: 260px; overflow-y: auto; padding: 4px; background: #121212fa; border: 1px solid #ffffff3d; border-radius: 3px; box-shadow: 0 16px 42px #000c; color: #fff; user-select: none; font: 600 calc(14px * var(--fzs, 1))/1.25 FZKInter, sans-serif; }
      #fz-select-menu[hidden] { display: none !important; }
      #fz-select-menu::-webkit-scrollbar { width: 5px; }
      #fz-select-menu::-webkit-scrollbar-thumb { background: #ffffff47; }
      #fz-select-menu .fz-sel-grp { padding: 6px 10px 4px; font-size: .78em; letter-spacing: .09em; text-transform: uppercase; color: #ffffff73; }
      #fz-select-menu .fz-sel-opt { display: block; width: 100%; padding: .6em .8em; border: 0; border-radius: 2px; background: none; color: #ffffffe6; font: inherit; text-align: left; cursor: pointer; }
      #fz-select-menu .fz-sel-opt:is(:hover, .kbd-focus):not(:disabled) { background: #ffffff24; color: #fff; }
      #fz-select-menu .fz-sel-opt.active { background: #fff; color: #111; }
      #fz-select-menu .fz-sel-opt:disabled { opacity: .38; cursor: not-allowed; }
    `;
    (document.head || document.documentElement).appendChild(style);

    const menu = document.createElement('div');
    menu.id = 'fz-select-menu';
    menu.hidden = true;
    menu.setAttribute('role', 'listbox');

    let activeSelect = null;
    let kbdIdx = -1;
    let optButtons = [];

    function ensureMounted() {
      if (!menu.isConnected && document.body) document.body.appendChild(menu);
    }

    function closeSelectMenu() {
      if (menu.hidden) return;
      menu.hidden = true;
      menu.replaceChildren();
      activeSelect = null;
      optButtons = [];
      kbdIdx = -1;
    }

    function pickOption(sel, optionIndex) {
      if (!sel) return;
      const changed = sel.selectedIndex !== optionIndex;
      sel.selectedIndex = optionIndex;
      closeSelectMenu();
      if (changed) {
        sel.dispatchEvent(new Event('input', { bubbles: true }));
        sel.dispatchEvent(new Event('change', { bubbles: true }));
      }
    }

    function positionMenu(sel) {
      const r = sel.getBoundingClientRect();
      if (!r || (r.width === 0 && r.height === 0)) return closeSelectMenu();
      const vw = window.innerWidth;
      const vh = window.innerHeight;
      const width = Math.max(r.width, 160);
      menu.style.minWidth = width + 'px';
      menu.style.maxWidth = Math.min(vw - 16, Math.max(width + 80, 320)) + 'px';
      const mh = Math.min(menu.scrollHeight || 220, 260);
      const spaceBelow = vh - r.bottom - 8;
      const top = spaceBelow >= Math.min(mh, 140) || spaceBelow >= r.top
        ? Math.min(vh - 12 - Math.min(mh, spaceBelow), r.bottom + 3)
        : Math.max(8, r.top - mh - 3);
      const left = Math.max(8, Math.min(vw - width - 8, r.left));
      menu.style.left = Math.round(left) + 'px';
      menu.style.top = Math.round(top) + 'px';
    }

    function openSelectMenu(sel) {
      ensureMounted();
      if (!sel || sel.disabled || sel.multiple || (sel.size && sel.size > 1)) return;
      if (sel.classList.contains('adm-select-native')) return;
      if (activeSelect === sel && !menu.hidden) {
        closeSelectMenu();
        return;
      }

      activeSelect = sel;
      optButtons = [];
      menu.replaceChildren();

      const addOpt = (opt) => {
        const idx = opt.index;
        const btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'fz-sel-opt' + (idx === sel.selectedIndex ? ' active' : '');
        btn.disabled = !!opt.disabled;
        btn.textContent = opt.textContent || opt.label || opt.value;
        btn.dataset.optIndex = String(idx);
        btn.addEventListener('mousedown', (ev) => {
          ev.preventDefault();
          ev.stopPropagation();
          if (!opt.disabled) pickOption(sel, idx);
        });
        menu.appendChild(btn);
        if (!opt.disabled) optButtons.push(btn);
      };

      for (const child of Array.from(sel.children)) {
        if (child.tagName === 'OPTGROUP') {
          const grp = document.createElement('div');
          grp.className = 'fz-sel-grp';
          grp.textContent = child.label || '';
          menu.appendChild(grp);
          for (const opt of Array.from(child.children)) {
            if (opt.tagName === 'OPTION') addOpt(opt);
          }
        } else if (child.tagName === 'OPTION') {
          addOpt(child);
        }
      }

      if (!menu.children.length) return closeSelectMenu();

      menu.hidden = false;
      positionMenu(sel);

      const curBtn = optButtons.find((b) => b.classList.contains('active'));
      kbdIdx = curBtn ? optButtons.indexOf(curBtn) : 0;
      if (curBtn && typeof curBtn.scrollIntoView === 'function') {
        curBtn.scrollIntoView({ block: 'nearest' });
      }
    }

    function resolveSelectTarget(target) {
      if (!target || target.nodeType !== 1) return null;
      if (target.closest && target.closest('#fz-select-menu')) return null;
      if (target.tagName === 'SELECT') return target;
      if (target.closest) {
        const lbl = target.closest('label');
        if (lbl && !target.closest('button, input, textarea, a')) {
          const inside = lbl.querySelector('select');
          if (inside && !lbl.querySelector('input, textarea')) return inside;
        }
      }
      return null;
    }

    window.addEventListener('mousedown', (e) => {
      if (e.button !== 0) return;
      if (e.target && e.target.closest && e.target.closest('#fz-select-menu')) return;
      const sel = resolveSelectTarget(e.target);
      if (sel) {
        if (sel.disabled || sel.multiple || (sel.size && sel.size > 1) || sel.classList.contains('adm-select-native')) return;
        e.preventDefault();
        e.stopPropagation();
        try { sel.focus({ preventScroll: true }); } catch {}
        openSelectMenu(sel);
        return;
      }
      if (!menu.hidden) closeSelectMenu();
    }, true);

    window.addEventListener('click', (e) => {
      const sel = resolveSelectTarget(e.target);
      if (sel && !sel.disabled && !sel.multiple && !(sel.size && sel.size > 1) && !sel.classList.contains('adm-select-native')) {
        e.preventDefault();
        e.stopPropagation();
      }
    }, true);

    window.addEventListener('keydown', (e) => {
      if (!menu.hidden && activeSelect) {
        if (e.key === 'Escape') {
          e.preventDefault();
          e.stopImmediatePropagation();
          closeSelectMenu();
          return;
        }
        if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
          e.preventDefault();
          e.stopImmediatePropagation();
          if (!optButtons.length) return;
          kbdIdx = (kbdIdx + (e.key === 'ArrowDown' ? 1 : -1) + optButtons.length) % optButtons.length;
          optButtons.forEach((b, i) => b.classList.toggle('kbd-focus', i === kbdIdx));
          optButtons[kbdIdx].scrollIntoView({ block: 'nearest' });
          return;
        }
        if (e.key === 'Enter' || e.key === ' ') {
          e.preventDefault();
          e.stopImmediatePropagation();
          const chosen = optButtons[kbdIdx];
          if (chosen) pickOption(activeSelect, Number(chosen.dataset.optIndex));
          return;
        }
      } else if (document.activeElement && document.activeElement.tagName === 'SELECT') {
        if (e.key === ' ' || e.key === 'Enter' || e.key === 'ArrowDown' || e.key === 'ArrowUp') {
          const sel = document.activeElement;
          if (!sel.disabled && !sel.multiple && !(sel.size && sel.size > 1)) {
            e.preventDefault();
            e.stopImmediatePropagation();
            openSelectMenu(sel);
          }
        }
      }
    }, true);

    window.addEventListener('resize', closeSelectMenu);
    window.addEventListener('scroll', (e) => {
      if (!menu.hidden && e.target !== menu) closeSelectMenu();
    }, true);
    window.addEventListener('blur', closeSelectMenu);
  })();

  // Textos do guia: [título, texto, teclas, parte em destaque]. As teclas usam o formato do kit: "K Abrir|Esc Sair".
  // Uma tela com mais de um painel separa os passos pelo id do painel que está aberto.
  const GUIDES = {
    admin: [['Módulos', 'Seis módulos ficam no menu e os outros nove em “Mais módulos”, com busca pelo nome.', 'F9 Abrir'], ['Veículos', 'Clique para escolher e dê dois cliques para criar. Digite um modelo que não está na lista para criar mesmo assim.'], ['Equipe', 'Escolha a ação, preencha os campos e confirme. Poderes, personagens e armas valem só para você.']],
    announce: [['Novo anúncio', 'Preencha título, descrição e categoria. A prévia mostra como todos os jogadores vão ver.']],
    bank: [['Sua conta', 'Confira seu saldo no cartão. Use as teclas de 1 a 6 para navegar entre as operações.', '', '.credit'], ['Movimentações', 'Saques, depósitos, transferências e boletos aparecem no extrato assim que acontecem.']],
    blips: [['Marcadores', 'Crie um marcador, use sua posição ou o ponto do mapa e escolha o ícone e uma das 82 cores.'], ['Área e emprego', 'Adicione um raio, limite por emprego ou importe os modelos de Leonida. Tudo é salvo e enviado a todos.']],
    cam: [['Câmera livre', 'Mova a câmera pelo cenário, escolha um dos 94 filtros e faça fotos limpas.']],
    carcontrol: [['Controles do carro', 'Ligue o motor, acenda as luzes e abra portas e janelas sem sair do banco.']],
    casino: [['Fichas e mesas', 'Compre ou venda fichas, defina a aposta e escolha entre roleta, blackjack e dados.']],
    chains: [['Colares e joias', 'Escolha uma peça e ajuste a posição em X, Y e Z até encaixar no personagem.']],
    chopshop: [['Desmanche', 'Coloque um item na bancada e escolha a serra ou a pistola pneumática.']],
    clothing: [['Provador', 'Troque de aba com Q e E, escolha a categoria e experimente a peça.', 'Q Anterior|E Próxima']],
    craft: [['Produção', 'Filtre por categoria, confira os materiais e fabrique. A barra mostra quanto falta.']],
    creator: {
      screen: [['Seu personagem', 'Escolha uma categoria e clique na peça para experimentar na hora. O total só é cobrado ao confirmar.'], ['Cores e variações', 'Quando a peça tem mais de uma cor ou estampa, as opções aparecem junto do nome dela.'], ['Câmera', 'Arraste o mouse para girar e use a roda para aproximar.']],
      people: [['Personagens', 'Escolha um personagem ou um espaço livre para criar outro.', 'Enter Jogar']],
      wake: [['Onde acordar', 'Escolha um local na lista ou direto no mapa. Sua última posição também aparece.', 'Enter Acordar']],
    },
    crosshair: [['Sua mira', 'Ajuste cor, formato, tamanho e abertura. A prévia muda na hora.']],
    dealership: [['Concessionária', 'Escolha o veículo e a cor, faça um teste ou compre. O carro vai direto para a sua garagem.']],
    doors: [['Portas e acessos', 'Cadastre portas próximas, defina senhas e escolha quais grupos podem abrir.']],
    emotes: [['Animações', 'Busque pelo nome ou troque de categoria com Q e E. Também funciona com /e e o nome no chat.', 'Q Anterior|E Próxima'], ['Favoritos', 'Favorite o que você mais usa para abrir pela roda. Estilos de andar ficam em /andar.']],
    ems: [['Chamados 192', 'Atenda pacientes, marque o hospital no GPS, reanime, cure ou use a maca.']],
    events: [['Encontros', 'Confirme presença, marque o GPS do evento e faça o check-in ao chegar.'], ['Ideias e torneios', 'Envie sugestões, vote nas ideias da cidade e inscreva-se nos torneios.']],
    fps: [['Perfis', 'Escolha um perfil pronto ou ligue a meta de FPS para o ajuste ser automático.'], ['Ajuste fino', 'Mude distância, sombras e densidade, ou limpe o cache. O monitor pequeno abre com /fpshud.']],
    freeroam: [['Arenas', 'Vá direto para uma arena, crie um esportivo para testar e repare ou desvire o veículo.']],
    fuel: [['Abastecer', 'Digite os litros, use os atalhos ou pressione C para completar o tanque.', 'C Completar']],
    garage: [['Sua garagem', 'Retire, guarde, resgate ou transfira seus veículos. Q e E trocam o filtro.', 'Q Anterior|E Próximo']],
    heists: [['Alvos', 'Marque o GPS ou comece o arrombamento. A polícia recebe um alerta automático.']],
    houses: [['Imóveis', 'Veja casas à venda, as suas, a loja de móveis e o construtor. O mapa mostra onde fica cada uma.'], ['Móveis e obra', 'Compre móveis pelo carrinho ou abra o construtor: G liga a grade, H mostra os tetos e L acende a luz.']],
    hud: { settings: [['Seu HUD', 'Escolha o que aparece na tela, a unidade do velocímetro e as cores. Tudo muda na hora.']] },
    inventory: {
      screen: [['Sua mochila', 'Arraste para mover e use o botão direito para ver as opções do item.', 'Tab Abrir|Shift Enviar'], ['Acesso rápido', 'Deixe o que você mais usa nos atalhos de 1 a 5 e use sem abrir o inventário.', '1-5 Usar'], ['Roupas', 'A tecla K abre a roda de roupas.', 'K Roupas']],
      search: [['Revista', 'Veja o que a pessoa carrega e arraste para o seu lado o que for apreendido.']],
    },
    jail: [['Sua pena', 'Veja o tempo que falta. Cada tarefa do serviço comunitário tira 15 segundos.']],
    jobcreator: [['Criar organização', 'Defina cargos e salários e adicione cofre, garagem, loja, produção, roupas ou rota na sua posição.']],
    jobs: [['Trabalhos', 'Escolha um trabalho. O GPS marca os pontos da rota sozinho.']],
    mdt: [['Ocorrências', 'Registre boletins, consulte cidadãos e receba os alertas ao vivo.']],
    mechanic: [['Oficina', 'Entre no veículo para ver motor e lataria, reparar, lavar, instalar turbo e pintar.']],
    pause: { pause: [['Mapa', 'Clique no mapa ou em um local da lista para marcar o GPS.', 'N Dia / noite'], ['Configurações', 'Gráficos, áudio, voz e interface mudam na hora. Q e E trocam de aba.', 'Q Anterior|E Próxima'], ['Teclas', 'Busque o atalho, clique na tecla e pressione a nova. Fica salvo na sua conta.']] },
    pview: [['Objetos do jogo', 'Busque entre 15.857 objetos, troque o fundo, gire e salve a imagem com F10.', 'F10 Salvar']],
    racing: [['Circuitos', 'Escolha um circuito. O cronômetro e os pontos aparecem na tela e seu recorde entra no ranking.']],
    radio: [['Rádio', 'Digite uma frequência de 1.0 a 999.9 ou escolha um canal rápido.']],
    report: [['Falar com a equipe', 'Escolha a categoria e conte o que aconteceu. A equipe recebe na hora.']],
    routes: [['Rotas', 'Escolha uma rota e siga o GPS de ponto em ponto.']],
    scratchcard: [['Raspadinha', 'Segure e arraste para raspar. Três símbolos iguais valem o prêmio.']],
    shield: [['Proteção', 'Acompanhe alertas, risco de cada jogador, sensores e banimentos.'], ['Modos', 'Troque entre registrar, reverter, expulsar e banir. O modo pânico trava a criação de objetos.']],
    shop: [['Loja', 'Clique no produto para adicionar. O botão direito marca como favorito.'], ['Carrinho', 'Ajuste as quantidades e finalize tudo de uma vez.', 'Enter Comprar']],
    society: [['Empresa', 'Use o cofre, acompanhe a equipe e emita boletos. Eles chegam no FZ Bank do cidadão.']],
    wardrobe: [['Roupas', 'Clique em uma parte da roda para tirar ou vestir. O centro faz isso com tudo.', 'K Abrir']],
  };
  const WORDS = {
    en: ['Help', 'Exit', 'Back', 'Next', 'Got it', 'How to use', 'Use the mouse or the keyboard. Esc closes and returns to the game.'],
    pt: ['Ajuda', 'Sair', 'Voltar', 'Próximo', 'Entendi', 'Como usar', 'Use o mouse ou o teclado. Esc fecha e volta ao jogo.'],
    pl: ['Pomoc', 'Wyjdź', 'Wstecz', 'Dalej', 'Rozumiem', 'Jak używać', 'Użyj myszy lub klawiatury. Esc zamyka i wraca do gry.'],
    fr: ['Aide', 'Quitter', 'Retour', 'Suivant', 'Compris', 'Mode d’emploi', 'Utilisez la souris ou le clavier. Échap ferme et revient au jeu.'],
    es: ['Ayuda', 'Salir', 'Atrás', 'Siguiente', 'Entendido', 'Cómo usar', 'Usa el ratón o el teclado. Esc cierra y vuelve al juego.'],
  };
  const PASSIVE = ['notify', 'target', 'death', 'weaponwheel', 'helicam', 'bridge', 'phone', 'loading', 'chat'];
  const name = ((typeof GetParentResourceName === 'function' && GetParentResourceName()) || document.documentElement.dataset.fzResource || '').replace(/^framezero_/, '');
  if (!window.FZK || PASSIVE.includes(name)) return;

  const { pos, brand, line, row, h, p, tag, space, rule, hints, btn, main, A, on } = FZK;
  let lang = 'pt', steps = null, at = 0, last = 0, box = null;
  const setLang = (code) => { const k = String(code || '').slice(0, 2).toLowerCase(); if (WORDS[k]) lang = k; };
  try { setLang(window.FRAMEZERO_LOCALE || localStorage.getItem('framezero_locale') || document.documentElement.lang); } catch {}

  // Painel aberto agora: ignora HUDs e avisos, que não recebem o mouse
  function panel() {
    const own = GUIDES[name], ids = own && !Array.isArray(own) ? Object.keys(own) : null;
    return [...document.querySelectorAll('.fzk:not([hidden])')].find((e) => e !== box && e.id !== 'fzk-toast' && !e.classList.contains('ask') && (!ids || ids.includes(e.id)) && getComputedStyle(e).pointerEvents !== 'none' && e.childElementCount);
  }
  function draw() {
    const w = WORDS[lang], [title, text, keys, part] = steps[at], end = at === steps.length - 1;
    // Escurece a tela e deixa um recorte claro na parte explicada
    const spot = part && panel()?.querySelector(part), r = spot?.getBoundingClientRect(), round = spot && getComputedStyle(spot).borderRadius;
    const shade = `<div data-a="close" style="position:fixed;inset:0;overflow:hidden;pointer-events:auto;${r ? '' : 'background:#000b'}">${r ? `<i style="position:absolute;left:${r.left}px;top:${r.top}px;width:${r.width}px;height:${r.height}px;border-radius:${round};box-shadow:0 0 0 9999px #000b"></i>` : ''}</div>`;
    box.innerHTML = shade + pos(856, 342, 445, brand(`${w[0]}  /  ${FZK.esc(document.title.split('·').pop().trim())}`) + line(h(title), tag(`${FZK.num(at + 1)} / ${FZK.num(steps.length)}`, true)) + space + p(text) + (keys ? space + hints(keys) : '') + rule +
      line(hints('Esc ' + w[1]), row(at ? btn(w[2], '', '', A('back')) : '', main(end ? w[4] : w[3], '_Enter', A('next')))), 'frame', 'z-index:1;pointer-events:auto');
  }
  function open() {
    const e = panel(); if (!e) return;
    const own = GUIDES[name], w = WORDS[lang]; steps = (Array.isArray(own) ? own : own?.[e.id]) || [[w[5], w[6]]]; at = 0;
    if (!box) { box = document.createElement('section'); box.id = 'fz-guide'; box.className = 'fzk screen-guide'; box.style.zIndex = 2147483000; box.setAttribute('role', 'dialog'); on(box, { close, next, back }); }
    document.body.append(box); draw();
  }
  function close() { steps = null; box?.remove(); }
  function next() { if (at >= steps.length - 1) return close(); at++; draw(); }
  function back() { if (at) { at--; draw(); } }
  // O jogo também avisa do F1 por mensagem: as duas chegadas contam como uma
  function toggle() { const now = Date.now(); if (now - last < 240 || (!steps && !panel())) return; last = now; steps ? close() : open(); }

  document.addEventListener('click', (e) => { if (e.target.closest?.('[data-fz-help]')) { e.stopPropagation(); toggle(); } });
  addEventListener('keydown', (e) => {
    const stop = () => { e.preventDefault(); e.stopImmediatePropagation(); };
    if (e.key === 'F1') { if (steps || panel()) { stop(); toggle(); } return; }
    if (!steps) return;
    if (e.key === 'Escape') { stop(); close(); } else if (e.key === 'Enter' || e.key === 'ArrowRight') { stop(); next(); } else if (e.key === 'ArrowLeft' || e.key === 'Backspace') { stop(); back(); }
  }, true);
  addEventListener('help', (e) => e.preventDefault(), true);
  addEventListener('message', ({ data }) => {
    if (!data || typeof data !== 'object') return;
    if (data.locale) { setLang(data.locale); try { localStorage.setItem('framezero_locale', lang); } catch {} }
    if (data.action === 'fz:toggleGuide' || data.action === 'toggleGuide') return toggle();
    if (steps) setTimeout(() => { if (steps && !panel()) close(); }, 80);
  });
  window.FramezeroGuide = { open, close, sync() { if (steps && !panel()) close(); } };
})();
