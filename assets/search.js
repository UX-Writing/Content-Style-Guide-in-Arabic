{{- /*
  Site search (overrides the theme's Fuse.js search).
  Fuse scored long Arabic pages too low, so common words such as «الأزرار»
  returned nothing. This search:
  - indexes each section of a page (see assets/search-data.json),
  - normalizes Arabic: removes diacritics and tatweel, unifies أ إ آ ٱ → ا,
    ى → ي, ة → ه, ؤ → و, ئ → ي, and Arabic-Indic digits → 0-9,
  - matches every word of the query, with or without «ال» and common
    prefixes (و ف ب ل ك), and ranks title matches first,
  - shows the section title, its page, and a short excerpt.
*/ -}}
{{ $searchDataFile := printf "%s.search-data.json" .Language.Name }}
{{ $searchData := resources.Get "search-data.json" | resources.ExecuteAsTemplate $searchDataFile . | resources.Minify | resources.Fingerprint }}

(function () {
  const searchDataURL = '{{ partial "docs/links/resource-precache" $searchData }}';
  const MAX_RESULTS = 10;
  const EXCERPT_RADIUS = 40;

  const input = document.querySelector('#book-search-input');
  const results = document.querySelector('#book-search-results');

  if (!input) {
    return;
  }

  let index = null;

  input.addEventListener('focus', init);
  input.addEventListener('input', search);

  document.addEventListener('keydown', focusOnKeyDown);

  /**
   * @param {KeyboardEvent} event
   */
  function focusOnKeyDown(event) {
    if (event.key === 'k' && (event.metaKey || event.ctrlKey)) {
      event.preventDefault();
      input.focus();
      return;
    }

    if (input === document.activeElement || event.target.value !== undefined) {
      return;
    }

    if (event.key === '/') {
      event.preventDefault();
      input.focus();
    }
  }

  function init() {
    input.removeEventListener('focus', init); // init once
    input.required = true;

    fetch(searchDataURL)
      .then(response => response.json())
      .then(entries => {
        index = entries.map(entry => Object.assign(entry, {
          titleKey: normalize(entry.title),
          contentKey: normalize(entry.content)
        }));
      })
      .then(() => input.required = false)
      .then(search);
  }

  /**
   * Lowercase, strip Arabic diacritics and tatweel, unify letter forms.
   * Keeps one character per input character so positions stay the same
   * for the excerpt.
   * @param {String} text
   * @returns {String}
   */
  function normalize(text) {
    return text
      .toLowerCase()
      .replace(/[ً-ٰٟـ]/g, '​')
      .replace(/[أإآٱ]/g, 'ا')
      .replace(/ى/g, 'ي')
      .replace(/ة/g, 'ه')
      .replace(/ؤ/g, 'و')
      .replace(/ئ/g, 'ي')
      .replace(/[٠-٩]/g, d => String(d.charCodeAt(0) - 0x0660));
  }

  /**
   * Turn the query into words, each without «ال» or a leading و ف ب ل ك,
   * so «الأزرار» also finds «وأزرار» and «زر» finds «الزر».
   * @param {String} query
   * @returns {String[]}
   */
  function queryWords(query) {
    return normalize(query)
      .replace(/​/g, '')
      .split(/[\s،,؛;.:؟?!«»"'()\-]+/)
      .filter(Boolean)
      .map(word => {
        const stem = word.replace(/^(و|ف)?(ب|ل|ك)?(ال)/, '');
        return stem.length >= 2 ? stem : word;
      });
  }

  /**
   * Find a word in a normalized text, ignoring the zero-width marks left
   * where diacritics were.
   * @returns {Number} position, or -1
   */
  function find(text, word) {
    const pattern = word.split('').map(escapeRegExp).join('​*');
    const match = new RegExp(pattern).exec(text);
    return match ? match.index : -1;
  }

  function escapeRegExp(text) {
    return text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  }

  function search() {
    while (results.firstChild) {
      results.removeChild(results.firstChild);
    }

    if (!input.value || !index) {
      return;
    }

    const words = queryWords(input.value);
    if (!words.length) {
      return;
    }

    const hits = [];
    index.forEach(entry => {
      let score = 0;
      let firstMatch = -1;
      for (const word of words) {
        const inTitle = find(entry.titleKey, word);
        const inContent = find(entry.contentKey, word);
        if (inTitle < 0 && inContent < 0) {
          return; // every word must match
        }
        score += inTitle >= 0 ? 10 : 1;
        if (inContent >= 0 && (firstMatch < 0 || inContent < firstMatch)) {
          firstMatch = inContent;
        }
      }
      // Whole page entries rank a bit below their sections
      if (!entry.href.includes('#')) {
        score -= 0.5;
      }
      hits.push({ entry, score, firstMatch });
    });

    hits
      .sort((a, b) => b.score - a.score)
      .slice(0, MAX_RESULTS)
      .forEach(hit => results.appendChild(renderHit(hit)));
  }

  function renderHit(hit) {
    const li = document.createElement('li');
    const a = document.createElement('a');
    const small = document.createElement('small');

    a.href = hit.entry.href;
    a.textContent = hit.entry.title;
    small.textContent = hit.entry.title === hit.entry.page ? '' : hit.entry.page;

    li.appendChild(a);
    if (small.textContent) {
      li.appendChild(small);
    }

    if (hit.firstMatch >= 0) {
      const excerpt = document.createElement('p');
      excerpt.className = 'book-search-excerpt';
      excerpt.textContent = makeExcerpt(hit.entry.content, hit.firstMatch);
      li.appendChild(excerpt);
    }

    return li;
  }

  function makeExcerpt(text, position) {
    const start = Math.max(0, position - EXCERPT_RADIUS);
    const end = Math.min(text.length, position + EXCERPT_RADIUS * 2);
    return (start > 0 ? '…' : '') + text.slice(start, end).trim() + (end < text.length ? '…' : '');
  }
})();
