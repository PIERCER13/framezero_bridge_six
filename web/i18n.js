'use strict';
/* ============================================================================
   FRAMEZERO BRIDGE · SHARED NUI I18N (en · pt · pl · fr · es)
   Carregue via: https://cfx-nui-framezero_bridge/web/i18n.js
   ============================================================================ */
(() => {
  const SUPPORTED = ['en', 'pt', 'pl', 'fr', 'es'];
  const ALIASES = {
    en: 'en', 'en-us': 'en', 'en-gb': 'en', eng: 'en',
    pt: 'pt', 'pt-br': 'pt', 'pt_br': 'pt', ptbr: 'pt',
    pl: 'pl', 'pl-pl': 'pl', pol: 'pl',
    fr: 'fr', 'fr-fr': 'fr', fra: 'fr',
    es: 'es', 'es-es': 'es', 'es-mx': 'es', esp: 'es',
  };

  function normalize(code) {
    const raw = String(code || '').trim().toLowerCase();
    return ALIASES[raw] || (SUPPORTED.includes(raw) ? raw : 'pt');
  }

  let current = normalize(
    window.FRAMEZERO_LOCALE ||
    (typeof localStorage !== 'undefined' && localStorage.getItem('framezero_locale')) ||
    document.documentElement.lang ||
    'pt'
  );

  const listeners = new Set();
  const COMMON = {
    en: { how: 'HOW IT WORKS', close: 'CLOSE', exit: 'EXIT', back: 'BACK', next: 'NEXT', gotit: 'GOT IT', of: 'OF', search: 'Search...', confirm: 'CONFIRM', cancel: 'CANCEL', save: 'SAVE', buy: 'BUY', open: 'OPEN' },
    pt: { how: 'COMO FUNCIONA', close: 'FECHAR', exit: 'SAIR', back: 'VOLTAR', next: 'PRÓXIMO', gotit: 'ENTENDI', of: 'DE', search: 'Buscar...', confirm: 'CONFIRMAR', cancel: 'CANCELAR', save: 'SALVAR', buy: 'COMPRAR', open: 'ABRIR' },
    pl: { how: 'JAK TO DZIAŁA', close: 'ZAMKNIJ', exit: 'WYJDŹ', back: 'WSTECZ', next: 'DALEJ', gotit: 'ROZUMIEM', of: 'Z', search: 'Szukaj...', confirm: 'POTWIERDŹ', cancel: 'ANULUJ', save: 'ZAPISZ', buy: 'KUP', open: 'OTWÓRZ' },
    fr: { how: 'COMMENT ÇA MARCHE', close: 'FERMER', exit: 'QUITTER', back: 'RETOUR', next: 'SUIVANT', gotit: 'COMPRIS', of: 'SUR', search: 'Rechercher...', confirm: 'CONFIRMER', cancel: 'ANNULER', save: 'ENREGISTRER', buy: 'ACHETER', open: 'OUVRIR' },
    es: { how: 'CÓMO FUNCIONA', close: 'CERRAR', exit: 'SALIR', back: 'ATRÁS', next: 'SIGUIENTE', gotit: 'ENTENDIDO', of: 'DE', search: 'Buscar...', confirm: 'CONFIRMAR', cancel: 'CANCELAR', save: 'GUARDAR', buy: 'COMPRAR', open: 'ABRIR' },
  };

  const api = {
    supported: SUPPORTED,
    normalize,
    getLocale: () => current,
    setLocale(code) {
      const next = normalize(code);
      if (next === current) return current;
      current = next;
      try { localStorage.setItem('framezero_locale', next); } catch {}
      document.documentElement.lang = next;
      listeners.forEach((fn) => { try { fn(next); } catch {} });
      return current;
    },
    onChange(fn) {
      if (typeof fn === 'function') listeners.add(fn);
      return () => listeners.delete(fn);
    },
    t(dict, key, fallback) {
      const pack = (dict && (dict[current] || dict.en || dict.pt)) || COMMON[current] || COMMON.en;
      return (pack && pack[key]) || (dict && dict.en && dict.en[key]) || (COMMON[current] && COMMON[current][key]) || fallback || key;
    },
    common: (key) => (COMMON[current] && COMMON[current][key]) || COMMON.en[key] || key,
  };

  window.addEventListener('message', (e) => {
    const d = e.data;
    if (!d || typeof d !== 'object') return;
    if (d.action === 'setLocale' && d.locale) api.setLocale(d.locale);
    else if (d.locale && typeof d.locale === 'string') api.setLocale(d.locale);
  });

  window.FramezeroI18n = api;
})();
