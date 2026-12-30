'use strict';
/* ============================================================================
   FRAMEZERO INTERACTIVE TUTORIAL ENGINE + UNIFIED BOTTOM HINT DOCK ("F1 COMO FUNCIONA")
   Padrao alto-contraste Preto Fosco + Branco Puro chanfrado (15 referencias).
   Zero requestAnimationFrame ocioso!
   ============================================================================ */
(() => {
  if (window.__FZ_GUIDE_INIT__) return;
  window.__FZ_GUIDE_INIT__ = true;

  // ==========================================================================
  // FRAMEZERO UNIVERSAL CEF <SELECT> DROPDOWN ENGINE (ZexM / GTA VI OSR Fix)
  // No CEF offscreen do ZexM, popups nativos de <select> do SO nao abrem.
  // Este motor substitui o popup nativo por um menu DOM flutuante no padrao
  // Framezero para TODAS as NUIs automaticamente, disparando input/change reais.
  // ==========================================================================
  (() => {
    if (window.__FZ_SELECT_FIX__) return;
    window.__FZ_SELECT_FIX__ = true;

    const style = document.createElement('style');
    style.id = 'fz-select-fix-css';
    style.textContent = `
      #fz-select-menu {
        position: fixed;
        z-index: 2147483640;
        min-width: 140px;
        max-height: 260px;
        overflow-y: auto;
        background: rgba(12, 13, 17, 0.98);
        border: 1px solid rgba(255, 255, 255, 0.24);
        box-shadow: 0 16px 42px rgba(0, 0, 0, 0.82);
        padding: 4px;
        font-family: Inter, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
        color: #ffffff;
        user-select: none;
      }
      #fz-select-menu[hidden] { display: none !important; }
      #fz-select-menu::-webkit-scrollbar { width: 5px; }
      #fz-select-menu::-webkit-scrollbar-thumb { background: rgba(255, 255, 255, 0.28); }
      #fz-select-menu .fz-sel-grp {
        padding: 6px 10px 4px;
        font-size: 10px;
        font-weight: 800;
        letter-spacing: 0.09em;
        text-transform: uppercase;
        color: rgba(255, 255, 255, 0.45);
      }
      #fz-select-menu .fz-sel-opt {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 10px;
        width: 100%;
        padding: 8px 11px;
        border: 0;
        background: transparent;
        color: rgba(255, 255, 255, 0.9);
        font: 600 12.5px/1.25 Inter, system-ui, sans-serif;
        text-align: left;
        cursor: pointer;
        transition: background 0.1s ease, color 0.1s ease;
      }
      #fz-select-menu .fz-sel-opt:hover:not(:disabled),
      #fz-select-menu .fz-sel-opt.kbd-focus:not(:disabled) {
        background: rgba(255, 255, 255, 0.14);
        color: #ffffff;
      }
      #fz-select-menu .fz-sel-opt.active {
        background: #ffffff;
        color: #0c0d10;
        font-weight: 800;
      }
      #fz-select-menu .fz-sel-opt:disabled {
        opacity: 0.38;
        cursor: not-allowed;
      }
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

  const resName = (typeof GetParentResourceName === 'function' ? GetParentResourceName() : '') ||
    (document.documentElement.dataset.fzResource || '');

  const GUIDES = {
    framezero_pause: {
      name: 'MENU DE PAUSA & CONFIGURAÇÕES (ESC)',
      visibleSel: '#pauseRoot:not([hidden])',
      hints: [['Q/E', 'ABAS'], ['ESC', 'CONTINUAR']],
      steps: [
        { title: 'MAPA AO VIVO DE LEONIDA', text: 'Veja sua posição atual em tempo real, clique em qualquer lugar do mapa ou em um ponto da lista para marcar GPS instantaneamente.', target: '#pzMapStage' },
        { title: 'TECLAS & ATALHOS', text: 'Pesquise qualquer sistema do servidor, clique no botão branco da tecla e pressione o novo atalho desejado. Tudo fica salvo na sua conta.', target: '[data-tab="keys"]' },
        { title: 'GRÁFICOS, RESOLUÇÃO & FPS BOOST', text: 'Escolha perfis de FPS (Ultra até Ultra FPS), ajuste distância de renderização (LOD), sombras e filtros visuais em tempo real ou abra as configurações nativas do GTA VI.', target: '[data-tab="graphics"]' },
        { title: 'ÁUDIO, INTERFACE & SESSÃO', text: 'Controle volumes de som 3D e rádio, alcance de voz, modo daltônico, idioma e opções seguras de troca de personagem ou desconexão.', target: '[data-tab="audio"]' },
      ],
    },
    framezero_multichar: {
      name: 'SELETOR DE PERSONAGEM',
      visibleSel: '#mc-root:not([hidden])',
      hints: [['▲▼', 'ESCOLHER'], ['1-6', 'ATALHO'], ['C', 'CONFIGURAÇÕES'], ['ENTER', 'JOGAR']],
      steps: [
        { title: 'ESCOLHA SEU PERSONAGEM', text: 'Selecione um personagem nos espaços da direita ou clique num espaço livre para criar um novo morador de Leonida.', target: '.mc-slots', keys: [['1–6', 'Atalho'], ['ENTER', 'Jogar']] },
        { title: 'ENTRAR OU CONFIGURAR', text: 'Use ENTER para entrar na cidade com o personagem selecionado ou C para ajustar preferências.', target: '.mc-actions' },
      ],
    },
    framezero_spawn: {
      name: 'ESCOLHA ONDE ACORDAR',
      visibleSel: '#sp-root:not([hidden])',
      hints: [['1-7', 'ESCOLHER LOCAL'], ['CLIQUE', 'MARCAR NO MAPA'], ['ENTER', 'ACORDAR']],
      steps: [
        { title: 'PONTOS DE PARTIDA', text: 'Escolha um ponto de spawn na lista da esquerda (ou pelas teclas 1 a 7), incluindo sua Última Localização.', target: '.sp-list', keys: [['1–7', 'Escolher'], ['ENTER', 'Acordar']] },
        { title: 'MAPA INTERATIVO DE LEONIDA', text: 'Clique diretamente em qualquer pin sobre o mapa oficial de Leonida para selecionar onde deseja acordar.', target: '.sp-map-wrap' },
      ],
    },
    framezero_admin: {
      name: 'PAINEL ADMIN',
      visibleSel: '#fz:not([hidden])',
      hints: [['F9', 'ABRIR/FECHAR'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'PAINEL ADMIN FRAMEZERO', text: 'Sidebar organizada por categorias (Veículos & Mundo, Personagem & Arsenal, Moderação & Equipe e Gestão do Servidor) com busca instantânea de módulos.', target: '.fz-adm-side', keys: [['F9', 'Abrir/Fechar'], ['ESC', 'Sair']] },
        { title: 'VEÍCULOS, TELEPORTE & CLIMA', text: 'Spawne veículos, repare/descapote/turbine o carro atual, teleporte por Leonida, ajuste clima/hora e limpe entidades em raio de 35m.', target: '.fz-adm-main' },
        { title: 'PODERES, PEDS (777) & ARSENAL (89)', text: 'Alterne Noclip, Godmode, Invisível e Super Velocidade em Poderes & Utilidades; busque 777 NPCs/Animais em Peds & NPCs; entregue qualquer arma GTA VI em Arsenal & Armas.' },
      ],
    },
    framezero_inventory: {
      name: 'INVENTÁRIO & REVISTA',
      visibleSel: '#screen:not([hidden]), #revista-root:not([hidden])',
      hints: [['ARRASTAR', 'MOVER'], ['SHIFT+CLIQUE', 'ENVIAR'], ['1-5', 'ATALHOS'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'SUA MOCHILA', text: 'Visualize seus itens por raridade, filtre por categoria e acompanhe o peso carregado no topo.', target: '#left', keys: [['TAB', 'Abrir/Fechar'], ['1–5', 'Acesso rápido']] },
        { title: 'CHÃO, PORTA-MALAS E REVISTA', text: 'No painel direito você interage com itens no chão, porta-malas, baús ou equipamentos na revista policial.', target: '#right, .rev-equip' },
        { title: 'ACESSO RÁPIDO (1 A 5)', text: 'Arraste armas e itens frequentes para os 5 slots inferiores e ative sem abrir o inventário.', target: '#quick' },
        { title: 'MENU RADIAL DE ROUPAS (K)', text: 'Para tirar e colocar roupas, pressione K (ou /roupa). Para alternar armas no scroll, gire a rodinha do mouse.', keys: [['K', 'Radial Roupas'], ['SCROLL', 'Roda de Armas']] },
      ],
    },
    framezero_wardrobe: {
      name: 'RADIAL DE ROUPAS',
      visibleSel: '#radial-root:not([hidden])',
      hints: [['K', 'ABRIR/FECHAR'], ['RMB', 'FECHAR'], ['ESC', 'SAIR']],
      steps: [
        { title: 'MENU RADIAL DE VESTUÁRIO', text: 'Retire ou recoloque individualmente chapéu, óculos, máscara, colar, camisa, colete, mochila, luvas, relógio, joias, calça, meias e sapatos.', target: '#wheelWrap' },
        { title: 'BOTÃO CENTRAL (TUDO)', text: 'Clique no centro da roda para tirar ou vestir todas as peças de uma só vez.', target: '#hubBtn' },
      ],
    },
    framezero_creator: {
      name: 'PERSONAGEM, MULTI-CHAR & SPAWN',
      visibleSel: '#screen.open, #mc-root:not([hidden]), #sp-root:not([hidden])',
      hints: [['Q/E', 'ABA'], ['TAB', 'SEÇÃO'], ['ENTER', 'CONFIRMAR'], ['A/D', 'GIRAR'], ['ESC', 'SAIR']],
      steps: [
        { title: 'CRIADOR, ROUPAS, BARBEARIA & TATUAGEM', text: 'Experimente peças, cabelos, barbas e tatuagens sem compromisso. O Total da Compra aparece no topo direito e só é cobrado ao confirmar.', keys: [['1–4', 'Câmera'], ['Z', 'Desfazer'], ['X', 'Aleatório']] },
        { title: 'CATEGORIAS E GRADE DE PEÇAS', text: 'Expanda a categoria desejada na esquerda e clique na peça para experimentar em tempo real no personagem.', target: '.parts' },
        { title: 'TROCAR TEXTURA / VARIANTE', text: 'Quando a peça tiver mais de uma cor ou estampa, a barra TEXTURA / VARIANTE aparece logo abaixo da grade.', target: '.fz-textures, .fz-options' },
        { title: 'CÂMERA E DETALHES', text: 'Pressione 1 (Rosto), 2 (Tronco), 3 (Pernas) ou 4 (Corpo inteiro) e use A / D ou arraste o mouse para girar.', target: '.fz-camera' },
      ],
    },
    framezero_clothing: {
      name: 'PROVADOR RÁPIDO',
      visibleSel: '#app .panel',
      hints: [['Q/E', 'ABAS'], ['ENTER', 'SELECIONAR'], ['ESC', 'VOLTAR']],
      steps: [
        { title: 'PROVADOR DE ROUPAS', text: 'Navegue pelas abas com Q e E, escolha a categoria e selecione a peça e textura desejada.', target: '.panel' },
      ],
    },
    framezero_emotes: {
      name: 'INTERAÇÕES & EMOTES',
      visibleSel: '#fz:not([hidden])',
      hints: [['Q/E', 'CATEGORIA'], ['B', 'RODA RÁPIDA'], ['X', 'PARAR'], ['ESC', 'FECHAR']],
      steps: [
        { title: '1.344 INTERAÇÕES NATIVAS GTA VI', text: 'Use a busca ou a barra vertical de categorias à direita (teclas Q e E) para navegar por Danças, Sentar, Props, Expressões e Caminhadas.', target: '#mainPanel', keys: [['F6', 'Menu'], ['B', 'Roda Rápida'], ['X', 'Parar']] },
        { title: 'FAVORITOS & ATALHOS', text: 'Favorite animações ou use /e <nome> e /andar <estilo> direto no chat.' },
      ],
    },
    framezero_sound: {
      name: 'SOM 3D & BOOMBOX',
      visibleSel: '#app:not(.hidden):not([hidden])',
      hints: [['/SOM', 'ABRIR'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'PLAYER UNIVERSAL GTA VI', text: 'Busque ou cole links do YouTube, Spotify, Deezer ou SoundCloud com sincronia 3D em tempo real.', target: '#app' },
        { title: 'BOOMBOX, CARRO E FONES', text: 'Toque no som automotivo, coloque uma Boombox no chão para a galera ouvir ou use Fones privados.' },
      ],
    },
    framezero_garage: {
      name: 'GARAGEM',
      visibleSel: '#menu:not([hidden])',
      hints: [['Q/E', 'FILTRO'], ['G', 'GUARDAR'], ['ENTER', 'RETIRAR'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'GARAGEM PESSOAL LEONIDA', text: 'Filtre seus veículos entre Todos, Favoritos e Na Rua (Q/E), retire, resgate veículos apreendidos, guarde (G) ou transfira para outro cidadão.', target: '#menu' },
      ],
    },
    framezero_dealership: {
      name: 'CONCESSIONÁRIA',
      visibleSel: '#menu:not([hidden])',
      hints: [['F', 'BUSCAR'], ['←/→', 'VEÍCULO'], ['ENTER', 'COMPRAR'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'CONCESSIONÁRIA LEONIDA MOTORS', text: 'Explore os veículos nativos do GTA VI e exclusivos Framezero (BMW M2 G87, Dodge Charger EV, RAM TRX), escolha a pintura, faça Test-Drive em instância privada ou compre com envio direto para sua garagem.', target: '#menu' },
      ],
    },
    framezero_cam: {
      name: 'FREECAM & ESTÚDIO FOTO',
      visibleSel: '#fz:not([hidden])',
      hints: [['WASD', 'MOVER'], ['Q/E', 'ALTURA'], ['ESC', 'SAIR']],
      steps: [
        { title: 'CÂMERA LIVRE & MODO FOTO', text: 'Mova a câmera livremente pelo cenário, aplique 94 filtros cinematográficos e capture fotos limpas.', target: '#fz' },
      ],
    },
    framezero_pview: {
      name: 'PROP VIEWER STUDIO',
      visibleSel: '#panel:not([hidden]), #hud:not([hidden])',
      hints: [['TAB/G', 'PAINEL'], ['A/D', 'PROP'], ['F10', 'FOTO'], ['ESC', 'SAIR']],
      steps: [
        { title: 'CATÁLOGO DE 15.857 PROPS GTA VI', text: 'Pesquise qualquer objeto prop_am_* do GTA VI, troque o fundo chroma, gire o objeto e capture em PNG com F10.', target: '#panel' },
      ],
    },
    framezero_hud: {
      name: 'PERSONALIZAR HUD',
      visibleSel: '#settingsModal:not([hidden])',
      hints: [['/HUD', 'CONFIGURAR'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'BUNDLE UI LEONIDA', text: 'Personalize Status, Carteira, Bússola 360°, Velocímetro (KM/H ou MPH) e paleta de cores.', target: '#settingsModal .box' },
      ],
    },
    framezero_chains: {
      name: 'JOALHERIA & COLARES 3D',
      visibleSel: '#fz:not([hidden])',
      hints: [['/COLAR', 'ABRIR'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'COLARES, CORDÕES & PINGENTES', text: 'Equipe correntes e pingentes reais do GTA VI com física Secondary Motion e ajuste fino X/Y/Z.', target: '#fz' },
      ],
    },
    framezero_crosshair: {
      name: 'EDITOR DE MIRA',
      visibleSel: 'main:not([hidden])',
      hints: [['ENTER', 'SALVAR'], ['ESC', 'SAIR']],
      steps: [
        { title: 'MIRA PERSONALIZADA', text: 'Ajuste cor, formato, tamanho, espessura e abertura da mira com prévia ao vivo no centro da tela.', target: 'main section' },
      ],
    },
    framezero_houses: {
      name: 'CASAS, MÓVEIS & CONSTRUTOR',
      visibleSel: '#fz-houses-root:not([hidden]), #win:not([hidden])',
      hints: [['1-2', 'TROCAR SEÇÃO'], ['3', 'LOJA MÓVEIS'], ['4', 'CONSTRUIR'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'IMÓVEIS EM LEONIDA', text: 'Alterne entre À Venda, Minhas Casas, Loja de Móveis e Construtor. Clique nos pins do mapa para localizar cada imóvel.', target: '.hs-nav, #win' },
        { title: 'LOJA DE MÓVEIS & CONSTRUTOR', text: 'Compre móveis no carrinho (aba 3) ou abra o Modo Construtor (aba 4) com Grid (G), Tetos (H), Luz (L) e peças modulares.' },
      ],
    },
    framezero_doors: {
      name: 'GERENCIADOR DE PORTAS',
      visibleSel: '#win:not([hidden])',
      hints: [['ENTER', 'SELECIONAR'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'PORTAS & ACESSOS', text: 'Cadastre portas próximas, digite senhas, destrave fechaduras ou configure grupos autorizados.', target: '#win' },
      ],
    },
    framezero_fuel: {
      name: 'POSTO DE COMBUSTÍVEL',
      visibleSel: 'main:not([hidden])',
      hints: [['ENTER', 'ABASTECER'], ['C', 'COMPLETAR'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'ABASTECIMENTO RÁPIDO', text: 'Digite quantos litros deseja, clique nos atalhos rápidos (10L, 20L, 30L, 50L) ou pressione C para completar o tanque.', target: 'main section' },
      ],
    },
    framezero_report: {
      name: 'CENTRAL DE CHAMADOS',
      visibleSel: 'main:not([hidden])',
      hints: [['ENTER', 'ENVIAR'], ['ESC', 'SAIR']],
      steps: [
        { title: 'ENVIAR CHAMADO À EQUIPE', text: 'Escolha a categoria e descreva claramente sua dúvida, problema ou denúncia.', target: 'main section' },
      ],
    },
    framezero_loading: {
      name: 'TELA DE CARREGAMENTO',
      visibleSel: '#loading-root:not([hidden])',
      hints: [['ESPAÇO', 'PLAY/PAUSE'], ['M', 'MUDO'], ['←/→', 'FAIXA']],
      steps: [
        { title: 'PLAYER & REDES SOCIAIS', text: 'Troque de música, ajuste o volume no player e clique na estrela ★ para salvar sua faixa padrão ao entrar.', target: '.player' },
        { title: 'LINKS OFICIAIS', text: 'Acesse Discord, redes sociais e a loja oficial do servidor pelos ícones no topo esquerdo.', target: '.topbar' },
      ],
    },
    framezero_bank: {
      name: 'FZ BANK',
      visibleSel: '#bank-root:not([hidden])',
      hints: [['1-6', 'SEÇÕES'], ['CLIQUE', 'SELECIONAR'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'SUA CONTA EM LEONIDA', text: 'Acompanhe saldo em conta e dinheiro em mãos no topo direito e navegue pelas 6 seções à esquerda (teclas 1 a 6).', target: '.bk-nav' },
        { title: 'SAQUES, DEPÓSITOS, PIX E BOLETOS', text: 'Faça operações instantâneas e acompanhe todas as movimentações no extrato.', target: '.bk-panel' },
      ],
    },
    framezero_shop: {
      name: 'CONVENIÊNCIA 24H',
      visibleSel: '#shop-root:not([hidden])',
      hints: [['CLIQUE', 'ADICIONAR'], ['Q/E', 'ABA'], ['F', 'BUSCAR'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'LOJA DE CONVENIÊNCIA', text: 'Clique nos produtos para adicionar ao carrinho ou clique com o botão direito para favoritar.', target: '.sh-left' },
        { title: 'CARRINHO E CHECKOUT', text: 'Ajuste quantidades e pressione ENTER para finalizar a compra de uma só vez.', target: '.sh-cart' },
      ],
    },
    framezero_announce: {
      name: 'ANÚNCIO GLOBAL',
      visibleSel: '#ad-root:not([hidden])',
      hints: [['ESC', 'CANCELAR']],
      steps: [
        { title: 'NOVO ANÚNCIO (/AD)', text: 'Preencha título, descrição e categoria na esquerda e veja o Preview ao vivo na direita antes de enviar para todos os jogadores.', target: '.ad-form' },
      ],
    },
    framezero_chopshop: {
      name: 'BANCADA DE DESMANCHE',
      visibleSel: '#chop-root:not([hidden])',
      hints: [['CLIQUE', 'SELECIONAR'], ['TAB', 'TROCAR ABA'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'DESMANCHE & FERRAMENTAS', text: 'Coloque um item na bancada à esquerda e selecione a Serra Industrial ou Pistola Pneumática à direita.', target: '.ch-left' },
      ],
    },
    framezero_shield: {
      name: 'FZ SHIELD PRO',
      visibleSel: '#sh-root:not([hidden])',
      hints: [['/SHIELD', 'PAINEL'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'CENTRAL ANTI-CHEAT & ANTI-MODMENU', text: 'Monitore alertas ao vivo, Risk Score, Heartbeat anti-stop, 14 sensores independentes e banimentos persistentes.', target: '.sh-nav' },
        { title: 'MODOS & LOCKDOWN (PÂNICO)', text: 'Alterne entre LOG, REVERT, KICK e BAN em 1 clique ou ative o Modo Pânico para travar spawn de entidades e explosões imediatamente.', target: '.sh-modes' },
      ],
    },
    framezero_radio: {
      name: 'RÁDIO TÁTICO',
      visibleSel: '#rd-root:not([hidden])',
      hints: [['/RADIO', 'ABRIR'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'FREQUÊNCIA & PRESETS', text: 'Digite uma frequência de 1.0 a 999.9 MHz ou escolha os canais rápidos da Polícia (911), EMS (192), Mecânica (500) e Facção (100).' },
      ],
    },
    framezero_jail: {
      name: 'SISTEMA PENITENCIÁRIO',
      visibleSel: '#jl-panel:not([hidden])',
      hints: [['/PRISAO', 'PAINEL'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'PENA & SERVIÇO COMUNITÁRIO', text: 'Acompanhe o tempo restante da pena e realize tarefas de serviço comunitário para reduzir 15 segundos por atividade.' },
      ],
    },
    framezero_mdt: {
      name: 'MDT POLICIAL',
      visibleSel: '#mdt-root:not([hidden])',
      hints: [['/MDT', 'TABLET'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'OCORRÊNCIAS, MANDADOS E DISPATCH', text: 'Registre B.O.s, consulte cidadãos, receba alertas 10-90 em tempo real e acione rapidamente Helicam, Revista e Rádio Tático.' },
      ],
    },
    framezero_craft: {
      name: 'BANCADA DE CRAFT',
      visibleSel: '#cr-root:not([hidden])',
      hints: [['/CRAFT', 'BANCADA'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'PRODUÇÃO & BLUEPRINTS', text: 'Filtre por categoria, confira os materiais necessários e clique em FABRICAR para produzir itens com barra de progresso ao vivo.' },
      ],
    },
    framezero_mechanic: {
      name: 'OFICINA MECÂNICA',
      visibleSel: '#mc-ui:not([hidden])',
      hints: [['/MECANICA', 'OFICINA'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'DIAGNÓSTICO, REPARO & TUNAGEM', text: 'Entre no veículo para visualizar integridade de Motor e Lataria em tempo real, reparar, lavar, instalar Turbo ou pintar a carroceria.' },
      ],
    },
    framezero_society: {
      name: 'EMPRESA & FACÇÃO',
      visibleSel: '#soc-root:not([hidden])',
      hints: [['/EMPRESA', 'PAINEL'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'COFRE CORPORATIVO & BOLETOS', text: 'Deposite ou saque do cofre da organização, acompanhe sua equipe e emita boletos que caem automaticamente no FZ BANK do cidadão.' },
      ],
    },
    framezero_jobs: {
      name: 'AGÊNCIA DE EMPREGOS',
      visibleSel: '#jobs-root:not([hidden])',
      hints: [['/EMPREGOS', 'AGÊNCIA'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'CARREIRAS EM LEONIDA', text: 'Escolha entre Entregador Express, Taxista, Pescador ou Motorista de Carga. O GPS marca automaticamente pontos reais de Leonida.' },
      ],
    },
    framezero_heists: {
      name: 'ASSALTOS LEONIDA',
      visibleSel: '#heists-root:not([hidden])',
      hints: [['/ASSALTOS', 'ALVOS'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'ALVOS, LOCKPICK & ALERTA 10-90', text: 'Marque o GPS do alvo ou inicie o arrombamento diretamente com o minigame DESTRAVAR. A polícia recebe alerta automático no MDT.' },
      ],
    },
    framezero_casino: {
      name: 'CASSINO LEONIDA',
      visibleSel: '#casino-root:not([hidden])',
      hints: [['/CASSINO', 'MESAS'], ['/DADOS', 'ROLAR'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'ROLETA, BLACKJACK 21 & DADOS', text: 'Compre ou saque fichas no topo, defina sua aposta e alterne entre Roleta, Blackjack 21 e Dados em tempo real.' },
      ],
    },
    framezero_ems: {
      name: 'SAMU 192 & RESGATE',
      visibleSel: '#ems-root:not([hidden])',
      hints: [['/EMS', 'PAINEL'], ['/192', 'CHAMAR'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'CHAMADOS 192, MACA & HOSPITAIS', text: 'Atenda cidadãos inconscientes, marque o GPS dos 6 hospitais reais de Leonida, reanime, cure ou posicione a maca médica.' },
      ],
    },
    framezero_racing: {
      name: 'CORRIDAS & RANKING',
      visibleSel: '#race-root:not([hidden])',
      hints: [['/CORRIDA', 'CIRCUITOS'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'CIRCUITOS DE LEONIDA & LEADERBOARD', text: 'Escolha um dos 4 circuitos reais, acompanhe o cronômetro e os checkpoints ao vivo e registre seu recorde no ranking persistente.' },
      ],
    },
    framezero_phone: {
      name: 'SMARTPHONE LEONIDA',
      visibleSel: '#phone-root:not([hidden])',
      hints: [['/CELULAR', 'ABRIR'], ['ESC', 'FECHAR']],
      steps: [
        { title: '10 APPS INTEGRADOS EM LEONIDA', text: 'Faça ligações de voz, envie SMS real, publique nos Classificados, acione 190/192 com GPS, consulte sua carteira, rádio, câmera e notas pessoais.' },
      ],
    },
    framezero_jobcreator: {
      name: 'JOB CREATOR',
      visibleSel: '#jc-root:not([hidden])',
      hints: [['/JOBCREATOR', 'ABRIR'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'CRIADOR DE EMPREGOS & FACÇÕES SEM CÓDIGO', text: 'Crie organizações, defina cargos e salários à esquerda e adicione pontos de Cofre, Garagem, Loja, Craft, Roupas ou Rota na sua posição atual com PolyZone.' },
      ],
    },
    framezero_freeroam: {
      name: 'FREEROAM & ARENAS',
      visibleSel: '#fr-root:not([hidden])',
      hints: [['/FREEROAM', 'ARENAS'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'ARENAS, DRIFT & SPAWNER RÁPIDO', text: 'Teleporte instantaneamente para arenas de Leonida, crie esportivos para teste ou repare e desvire seu veículo em 1 clique.' },
      ],
    },
    framezero_scratchcard: {
      name: 'RASPADINHA LEONIDA',
      visibleSel: '#sc-root:not([hidden])',
      hints: [['ARRASTAR', 'RASPAR'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'RASPE A PELÍCULA METÁLICA', text: 'Segure e arraste o mouse sobre o cartão prateado para revelar os 9 símbolos. Combine 3 símbolos iguais para ganhar o prêmio instantaneamente!', target: '.sc-board' },
      ],
    },
    framezero_events: {
      name: 'EVENTOS & LIGA LEONIDA',
      visibleSel: '#ev-root:not([hidden])',
      hints: [['1-3', 'ABAS'], ['/EVENTOS', 'ABRIR'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'ENCONTROS & CHECK-IN PRESENCIAL', text: 'Confirme presença (RSVP), marque o GPS do evento ativo e faça check-in ao chegar no local para somar presença.', target: '.ev-tabs' },
        { title: 'CAIXA DE IDEIAS & TORNEIOS', text: 'Envie sugestões para a cidade, vote nas ideias da comunidade e inscreva-se em torneios oficiais com premiação automática no banco.', target: '.ev-body' },
      ],
    },
    framezero_blips: {
      name: 'BLIP MANAGER GTA VI',
      visibleSel: '#bm-root:not([hidden])',
      hints: [['/BLIPS', 'ABRIR'], ['ESC', 'FECHAR']],
      steps: [
        { title: 'CRIAR & EDITAR BLIPS NATIVOS', text: 'Clique em + NOVO BLIP, capture sua posição ou o Waypoint marcado no mapa, escolha um ícone nativo GTA VI e uma das 82 cores oficiais.', target: '.bm-right' },
        { title: 'RAIO, EMPREGO & SINCRONIZAÇÃO', text: 'Adicione zona de raio no mapa, restrinja por emprego ou importe os Presets reais de Leonida. Tudo salva em JSON e sincroniza ao vivo para todos.', target: '.bm-left' },
      ],
    },
    framezero_template: {
      name: 'PAINEL FRAMEZERO',
      visibleSel: '#fz:not([hidden]), #app:not([hidden])',
      hints: [['ESC', 'FECHAR']],
      steps: [
        { title: 'INTERFACE FRAMEZERO', text: 'Use o mouse ou atalhos de teclado para navegar e pressione ESC a qualquer momento para fechar.' },
      ],
    },
  };

  const PASSIVE_RESOURCES = new Set([
    'framezero_notify', 'framezero_target', 'framezero_death',
    'framezero_weaponwheel', 'framezero_helicam', 'framezero_bridge',
    'framezero_phone', 'framezero_loading'
  ]);
  if (PASSIVE_RESOURCES.has(resName)) return;

  const GUIDE_UI_I18N = {
    en: { how: 'HOW IT WORKS', exit: 'EXIT', back: 'BACK', next: 'NEXT', gotit: 'GOT IT', of: 'OF', fallbackTitle: 'HOW TO USE THIS INTERFACE', fallbackText: 'Navigate with mouse or keyboard. Press ESC to close and return to the game.', helpKey: 'Help', closeKey: 'Close' },
    pt: { how: 'COMO FUNCIONA', exit: 'SAIR', back: 'VOLTAR', next: 'PRÓXIMO', gotit: 'ENTENDI', of: 'DE', fallbackTitle: 'COMO USAR ESTA INTERFACE', fallbackText: 'Navegue com o mouse ou teclado. Pressione ESC para fechar e voltar ao jogo.', helpKey: 'Ajuda', closeKey: 'Fechar' },
    pl: { how: 'JAK TO DZIAŁA', exit: 'WYJDŹ', back: 'WSTECZ', next: 'DALEJ', gotit: 'ROZUMIEM', of: 'Z', fallbackTitle: 'JAK KORZYSTAĆ Z INTERFEJSU', fallbackText: 'Nawiguj myszą lub klawiaturą. Naciśnij ESC, aby zamknąć i wrócić do gry.', helpKey: 'Pomoc', closeKey: 'Zamknij' },
    fr: { how: 'COMMENT ÇA MARCHE', exit: 'QUITTER', back: 'RETOUR', next: 'SUIVANT', gotit: 'COMPRIS', of: 'SUR', fallbackTitle: 'UTILISER CETTE INTERFACE', fallbackText: 'Naviguez à la souris ou au clavier. Appuyez sur ÉCHAP pour fermer et revenir en jeu.', helpKey: 'Aide', closeKey: 'Fermer' },
    es: { how: 'CÓMO FUNCIONA', exit: 'SALIR', back: 'ATRÁS', next: 'SIGUIENTE', gotit: 'ENTENDIDO', of: 'DE', fallbackTitle: 'CÓMO USAR ESTA INTERFAZ', fallbackText: 'Navega con el ratón o el teclado. Pulsa ESC para cerrar y volver al juego.', helpKey: 'Ayuda', closeKey: 'Cerrar' },
  };
  const GUIDE_LANG_ALIAS = { en: 'en', 'en-us': 'en', pt: 'pt', 'pt-br': 'pt', ptbr: 'pt', pl: 'pl', fr: 'fr', es: 'es' };
  let activeLang = GUIDE_LANG_ALIAS[String(window.FRAMEZERO_LOCALE || (typeof localStorage !== 'undefined' && localStorage.getItem('framezero_locale')) || document.documentElement.lang || 'pt').toLowerCase()] || 'pt';
  const uiStr = () => GUIDE_UI_I18N[activeLang] || GUIDE_UI_I18N.pt;

  const guide = GUIDES[resName] || {
    name: (resName || 'FRAMEZERO').replace(/^framezero_/i, '').toUpperCase(),
    visibleSel: '#app:not([hidden]), #fz:not([hidden]), #screen:not([hidden]), #panel:not([hidden]), main:not([hidden])',
    hints: [['ESC', uiStr().closeKey.toUpperCase()]],
    steps: [
      { title: uiStr().fallbackTitle, text: uiStr().fallbackText, keys: [['F1', uiStr().helpKey], ['ESC', uiStr().closeKey]] },
    ],
  };

  // Dock inferior direito unificado: [F1] COMO FUNCIONA | [ATALHOS...]
  const dock = document.createElement('div');
  dock.id = 'fz-guide-dock';
  dock.hidden = true;

  const helpBtn = document.createElement('button');
  helpBtn.id = 'fz-guide-btn';
  helpBtn.type = 'button';
  helpBtn.innerHTML = `<kbd>F1</kbd><span id="fz-guide-btn-lbl">${uiStr().how}</span>`;

  const hintsBar = document.createElement('div');
  hintsBar.id = 'fz-guide-hints';
  if (Array.isArray(guide.hints) && guide.hints.length) {
    hintsBar.innerHTML = guide.hints.map(([k, lbl]) => {
      const kbds = String(k).split('/').map(p => `<kbd>${p}</kbd>`).join('');
      return `<span class="fz-h-item">${kbds}<span>${lbl}</span></span>`;
    }).join('<span class="fz-h-sep">/</span>');
  }

  dock.appendChild(helpBtn);
  dock.appendChild(hintsBar);

  const overlay = document.createElement('div');
  overlay.id = 'fz-guide-overlay';
  overlay.hidden = true;
  overlay.innerHTML = `
    <div id="fz-guide-backdrop"></div>
    <div id="fz-guide-spotlight" hidden></div>
    <div id="fz-guide-card" role="dialog" aria-modal="true">
      <div class="fz-g-head">
        <span class="fz-g-kicker" id="fz-g-kicker">${uiStr().how} · ${guide.name}</span>
        <span class="fz-g-counter" id="fz-g-counter">1 ${uiStr().of} ${guide.steps.length}</span>
      </div>
      <h2 class="fz-g-title" id="fz-g-title"></h2>
      <p class="fz-g-text" id="fz-g-text"></p>
      <div class="fz-g-keys" id="fz-g-keys" hidden></div>
      <div class="fz-g-dots" id="fz-g-dots"></div>
      <div class="fz-g-foot">
        <button type="button" class="fz-g-btn" id="fz-g-close"><kbd>ESC</kbd><span id="fz-g-close-lbl">${uiStr().exit}</span></button>
        <div class="fz-g-actions">
          <button type="button" class="fz-g-btn" id="fz-g-prev"><span id="fz-g-prev-lbl">${uiStr().back}</span></button>
          <button type="button" class="fz-g-btn primary" id="fz-g-next"><kbd>ENTER</kbd><span id="fz-g-next-lbl">${uiStr().next}</span></button>
        </div>
      </div>
    </div>
  `;

  function applyGuideLocale(code) {
    const norm = GUIDE_LANG_ALIAS[String(code || '').toLowerCase()];
    if (!norm) return;
    activeLang = norm;
    try { localStorage.setItem('framezero_locale', norm); } catch {}
    const u = uiStr();
    const bLbl = helpBtn.querySelector('#fz-guide-btn-lbl'); if (bLbl) bLbl.textContent = u.how;
    const kLbl = overlay.querySelector('#fz-g-kicker'); if (kLbl) kLbl.textContent = `${u.how} · ${guide.name}`;
    const cLbl = overlay.querySelector('#fz-g-close-lbl'); if (cLbl) cLbl.textContent = u.exit;
    const pLbl = overlay.querySelector('#fz-g-prev-lbl'); if (pLbl) pLbl.textContent = u.back;
    if (isOpen) renderStep();
  }

  function mount() {
    if (!document.body) return;
    document.body.appendChild(dock);
    document.body.appendChild(overlay);
    syncVisibility();
  }

  let isOpen = false;
  let stepIdx = 0;

  function isUiVisible() {
    if (!guide.visibleSel) return true;
    const sels = guide.visibleSel.split(',');
    for (const raw of sels) {
      const el = document.querySelector(raw.trim());
      if (el) {
        const cs = getComputedStyle(el);
        if (cs.display !== 'none' && cs.visibility !== 'hidden' && Number(cs.opacity) > 0.01) {
          const r = el.getBoundingClientRect();
          if (r.width > 20 && r.height > 20) return true;
        }
      }
    }
    return false;
  }

  let lastVisState = false;
  function syncVisibility() {
    const vis = isUiVisible();
    document.querySelectorAll('.fz-help').forEach((old) => { old.style.display = 'none'; });
    dock.hidden = !vis;
    if (vis && !lastVisState) {
      try { window.focus(); } catch {}
    }
    lastVisState = vis;
    if (!vis && isOpen) closeTutorial();
  }

  function findTarget(sel) {
    if (!sel) return null;
    for (const part of sel.split(',')) {
      const el = document.querySelector(part.trim());
      if (el) {
        const r = el.getBoundingClientRect();
        if (r.width > 12 && r.height > 12) return el;
      }
    }
    return null;
  }

  function positionCard(rect) {
    const card = overlay.querySelector('#fz-guide-card');
    const vw = window.innerWidth, vh = window.innerHeight;
    const cw = Math.min(440, vw - 40);
    const ch = card.offsetHeight || 240;
    if (!rect) {
      card.style.left = Math.round((vw - cw) / 2) + 'px';
      card.style.top = Math.round((vh - ch) / 2) + 'px';
      return;
    }
    let left = rect.right + 20;
    let top = rect.top;
    if (left + cw > vw - 20) left = rect.left - cw - 20;
    if (left < 20) {
      left = Math.max(20, Math.min(vw - cw - 20, rect.left + (rect.width - cw) / 2));
      top = rect.bottom + 18;
      if (top + ch > vh - 68) top = Math.max(20, rect.top - ch - 18);
    }
    top = Math.max(20, Math.min(vh - ch - 68, top));
    card.style.left = Math.round(left) + 'px';
    card.style.top = Math.round(top) + 'px';
  }

  function renderStep() {
    const step = guide.steps[stepIdx] || guide.steps[0];
    const total = guide.steps.length;
    overlay.querySelector('#fz-g-counter').textContent = `${stepIdx + 1} ${uiStr().of} ${total}`;
    overlay.querySelector('#fz-g-title').textContent = step.title;
    overlay.querySelector('#fz-g-text').textContent = step.text;

    const keysBox = overlay.querySelector('#fz-g-keys');
    if (Array.isArray(step.keys) && step.keys.length) {
      keysBox.hidden = false;
      keysBox.innerHTML = step.keys.map(([k, lbl]) => `<span class="fz-g-chip"><kbd>${k}</kbd>${lbl}</span>`).join('');
    } else {
      keysBox.hidden = true;
      keysBox.innerHTML = '';
    }

    const dotsBox = overlay.querySelector('#fz-g-dots');
    dotsBox.innerHTML = guide.steps.map((_, i) =>
      `<span class="fz-g-dot ${i < stepIdx ? 'done' : i === stepIdx ? 'on' : ''}"></span>`
    ).join('');

    overlay.querySelector('#fz-g-prev').disabled = stepIdx === 0;
    overlay.querySelector('#fz-g-next-lbl').textContent = stepIdx >= total - 1 ? uiStr().gotit : uiStr().next;

    const spot = overlay.querySelector('#fz-guide-spotlight');
    const backdrop = overlay.querySelector('#fz-guide-backdrop');
    const targetEl = findTarget(step.target);
    if (targetEl) {
      const r = targetEl.getBoundingClientRect();
      const pad = 8;
      spot.hidden = false;
      backdrop.style.opacity = '0';
      spot.style.left = Math.max(4, r.left - pad) + 'px';
      spot.style.top = Math.max(4, r.top - pad) + 'px';
      spot.style.width = Math.min(window.innerWidth - 8, r.width + pad * 2) + 'px';
      spot.style.height = Math.min(window.innerHeight - 8, r.height + pad * 2) + 'px';
      positionCard(r);
    } else {
      spot.hidden = true;
      backdrop.style.opacity = '1';
      positionCard(null);
    }
  }

  function openTutorial() {
    if (!isUiVisible()) return;
    isOpen = true;
    stepIdx = 0;
    overlay.hidden = false;
    renderStep();
  }

  function closeTutorial() {
    isOpen = false;
    overlay.hidden = true;
  }

  function nextStep() {
    if (stepIdx >= guide.steps.length - 1) return closeTutorial();
    stepIdx++;
    renderStep();
  }

  function prevStep() {
    if (stepIdx > 0) { stepIdx--; renderStep(); }
  }

  helpBtn.addEventListener('click', (e) => { e.stopPropagation(); isOpen ? closeTutorial() : openTutorial(); });
  overlay.addEventListener('click', (e) => {
    if (e.target.closest('#fz-g-close') || e.target.id === 'fz-guide-backdrop') return closeTutorial();
    if (e.target.closest('#fz-g-next')) return nextStep();
    if (e.target.closest('#fz-g-prev')) return prevStep();
  });

  let lastF1Toggle = 0;
  let f1KeydownSeen = false;

  function isF1Event(e) {
    if (!e) return false;
    const k = String(e.key || '').toUpperCase();
    const c = String(e.code || '').toUpperCase();
    return k === 'F1' || c === 'F1' || e.keyCode === 112 || e.which === 112;
  }

  function triggerGuideToggle() {
    const now = Date.now();
    if (now - lastF1Toggle < 240) return;
    if (!isOpen && !isUiVisible()) return;
    lastF1Toggle = now;
    isOpen ? closeTutorial() : openTutorial();
  }

  function handleKeyDown(e) {
    if (isF1Event(e)) {
      if (isUiVisible() || isOpen) {
        f1KeydownSeen = true;
        e.preventDefault();
        e.stopImmediatePropagation();
        triggerGuideToggle();
      }
      return;
    }
    if (!isOpen) return;
    if (e.key === 'Escape' || e.keyCode === 27) { e.preventDefault(); e.stopImmediatePropagation(); closeTutorial(); }
    else if (e.key === 'Enter' || e.key === 'ArrowRight' || e.keyCode === 13 || e.keyCode === 39) { e.preventDefault(); e.stopImmediatePropagation(); nextStep(); }
    else if (e.key === 'ArrowLeft' || e.key === 'Backspace' || e.keyCode === 37 || e.keyCode === 8) { e.preventDefault(); e.stopImmediatePropagation(); prevStep(); }
  }

  function handleKeyUp(e) {
    if (!isF1Event(e)) return;
    if (f1KeydownSeen) {
      f1KeydownSeen = false;
      return;
    }
    if (isUiVisible() || isOpen) {
      e.preventDefault();
      e.stopImmediatePropagation();
      triggerGuideToggle();
    }
  }

  window.addEventListener('keydown', handleKeyDown, true);
  window.addEventListener('keyup', handleKeyUp, true);
  window.addEventListener('help', (e) => {
    if (isUiVisible() || isOpen) {
      e.preventDefault();
      triggerGuideToggle();
    }
  }, true);

  window.addEventListener('resize', () => { if (isOpen) renderStep(); });

  // Observer leve com debounce para sincronizar visibilidade sem rAF ocioso
  let syncTimer = 0;
  function scheduleSync() {
    if (syncTimer) return;
    syncTimer = setTimeout(() => { syncTimer = 0; syncVisibility(); }, 80);
  }

  const mo = new MutationObserver(scheduleSync);
  window.addEventListener('message', (e) => {
    if (e && e.data && typeof e.data === 'object') {
      if (e.data.locale) applyGuideLocale(e.data.locale);
      if (e.data.action === 'fz:toggleGuide' || e.data.action === 'toggleGuide') {
        triggerGuideToggle();
        return;
      }
    }
    scheduleSync();
  });

  function start() {
    mount();
    if (document.body) {
      mo.observe(document.body, { attributes: true, childList: true, subtree: true, attributeFilter: ['hidden', 'class', 'style'] });
    }
  }

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start);
  else start();

  window.FramezeroGuide = { open: openTutorial, close: closeTutorial, sync: syncVisibility };
})();
