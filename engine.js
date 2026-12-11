// Pure text logic (no GNOME imports) so it can be tested anywhere.
// A theme block in the CSS looks like:
//   /* ▼▼ ابدأ التعليق: ... لتفعيل ثيم NAME ▼▼
//   ...css...
//   ▲▲ نهاية ثيم NAME: ... ▲▲ */
// Activating a theme = deleting those two marker lines.

const START_RE = /^\/\*\s*▼▼.*لتفعيل ثيم\s+(.+?)\s*▼▼\s*$/;
const END_RE = /^▲▲\s*نهاية ثيم\s+(.+?):.*▲▲\s*\*\/\s*$/;
const HEADER_RE = /^\s*ثيم\s+\S+\s+رقم\s+\d+:\s*(.+?)\s*$/;

const SUBTITLES = {
    'Midnight blue': 'Deep midnight blue',
    'Deep plum': 'Dark plum purple',
    'Forest green': 'Dark forest green',
    'Blended': 'Blue to purple, then a dark corner',
    'Royal violet': 'Deep royal violet',
    'Sky mist': 'Light sky blue',
    'Mint cream': 'Creamy mint',
    'Lavender haze': 'Soft lavender',
    'Peach glow': 'Warm peach',
    'Silver cloud': 'Neutral silver grey',
    'Pistachio': 'Soft pistachio green',
};
const ARABIC = /[\u0600-\u06FF]/;

export const STOCK = '__stock__';   // "Ubuntu original": no customisation for that colour scheme (the default)
export const BASE = '__base__';     // "Dark brown": the base look of the file (dark scheme only)

const hex = n => Number(n).toString(16).padStart(2, '0');

export function parseThemes(css) {
    const lines = css.split('\n');
    const themes = [];
    let cur = null;
    let lastHeader = null;

    lines.forEach((line, i) => {
        if (!cur) {
            const h = HEADER_RE.exec(line);
            if (h)
                lastHeader = h[1];
            const m = START_RE.exec(line);
            if (m)
                cur = {id: m[1], name: m[1], start: i, header: lastHeader};
            return;
        }
        if (!END_RE.test(line))
            return;

        const body = lines.slice(cur.start + 1, i);
        const media = /@media\s*\(prefers-color-scheme:\s*(dark|light)\)/.exec(body.join('\n'));
        const gi = body.findIndex(l => l.includes('linear-gradient('));
        const colors = [];
        if (gi >= 0) {
            const re = /rgba?\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)/g;
            const chunk = body.slice(gi, gi + 8).join('\n');
            let c;
            while ((c = re.exec(chunk)) && colors.length < 3)
                colors.push(`#${hex(c[1])}${hex(c[2])}${hex(c[3])}`);
        }
        const sub = cur.header ? /\(([^()]*)\)\s*$/.exec(cur.header) : null;
        const label = cur.name.replace(/\s*-\s*[\u0600-\u06FF].*$/, '').trim();
        const parsedSub = sub ? sub[1] : '';
        themes.push({
            id: cur.id,
            name: cur.name,
            label,
            subtitle: SUBTITLES[label] ?? (ARABIC.test(parsedSub) ? '' : parsedSub),
            scheme: media ? media[1] : (/الفاتح/.test(cur.header ?? '') ? 'light' : 'dark'),
            colors,
            start: cur.start,
            end: i,
        });
        cur = null;
    });
    return themes;
}

// Split CSS text into top-level chunks: comments, @media blocks, plain rules, statements.
function splitTopLevel(text) {
    const chunks = [];
    let i = 0;
    let start = 0;
    let depth = 0;
    const push = (end, type) => {
        const t = text.slice(start, end);
        if (t.length)
            chunks.push({type, text: t});
        start = end;
    };
    while (i < text.length) {
        const c = text[i];
        if (c === '/' && text[i + 1] === '*') {
            const close = text.indexOf('*/', i + 2);
            const end = close < 0 ? text.length : close + 2;
            if (depth === 0) {
                // text before the comment (whitespace) stays with the previous chunk
                if (text.slice(start, i).trim() === '') {
                    i = end;
                    push(i, 'comment');
                    continue;
                }
            }
            i = end;
            continue;
        }
        if (c === '"' || c === "'") {
            let j = i + 1;
            while (j < text.length && text[j] !== c)
                j += text[j] === '\\' ? 2 : 1;
            i = j + 1;
            continue;
        }
        if (c === '{') {
            depth++;
        } else if (c === '}') {
            depth--;
            if (depth === 0) {
                i++;
                const body = text.slice(start, i);
                push(i, /^\s*@media/.test(body) ? 'media' : 'rule');
                continue;
            }
        } else if (c === ';' && depth === 0) {
            i++;
            push(i, 'stmt');
            continue;
        }
        i++;
    }
    push(text.length, 'rest');
    return chunks;
}

// Make colour scheme `scheme` look like stock: drop its @media blocks and
// confine every scheme-independent rule to the other scheme.
function stockify(text, scheme) {
    const other = scheme === 'dark' ? 'light' : 'dark';
    return splitTopLevel(text).map(ch => {
        if (ch.type === 'media') {
            const m = /prefers-color-scheme:\s*(dark|light)/.exec(ch.text);
            return m && m[1] === scheme ? '' : ch.text;
        }
        if (ch.type === 'rule')
            return `\n@media (prefers-color-scheme: ${other}) {${ch.text}\n}`;
        return ch.text;
    }).join('');
}


// Menus (popovers) for "Ubuntu original": use libadwaita's own popover colours so that a menu in
// any app (Files, the desktop...) looks exactly the same. The plain value comes first as a
// fallback for apps that don't define @popover_bg_color / @popover_fg_color.
const SEL = ':not(.ptyxis-window):not(.org-gnome-TextEditor)';
const STOCK_MENU = {
    dark: {
        bg: '#383838', bgName: '@popover_bg_color',
        fg: '#ffffff', fgName: '@popover_fg_color',
        dim: 'rgba(255, 255, 255, 0.5)', hover: 'rgba(255, 255, 255, 0.07)',
        border: 'rgba(0, 0, 0, 0.75)',
    },
    light: {
        bg: '#ffffff', bgName: '@popover_bg_color',
        fg: 'rgba(0, 0, 0, 0.8)', fgName: '@popover_fg_color',
        dim: 'rgba(0, 0, 0, 0.4)', hover: 'rgba(0, 0, 0, 0.07)',
        border: 'rgba(0, 0, 0, 0.23)',
    },
};
function stockMenuCss(scheme) {
    const m = STOCK_MENU[scheme];
    const w = `window${SEL}`;
    return `
@media (prefers-color-scheme: ${scheme}) {
  ${w} popover > contents {
    background-color: ${m.bg};
    background-color: ${m.bgName};
    background-image: none;
    border: 1px solid ${m.border};
    box-shadow: 0 1px 2px rgba(0, 0, 0, 0.3);
  }

  ${w} popover > arrow {
    background-color: ${m.bg};
    background-color: ${m.bgName};
    background-image: none;
    border: 1px solid ${m.border};
    box-shadow: none;
  }

  ${w} popover.menu modelbutton,
  ${w} popover.menu modelbutton label,
  ${w} popover.menu modelbutton box,
  ${w} popover.menu modelbutton .accelerator,
  ${w} popover.menu modelbutton label.accelerator,
  ${w} popover.menu modelbutton .dim-label,
  ${w} popover.menu check,
  ${w} popover.menu radio,
  ${w} popover.menu arrow,
  ${w} popover modelbutton,
  ${w} popover modelbutton label,
  ${w} popover listview > row,
  ${w} popover listview > row label,
  ${w} menuitem,
  ${w} menuitem label {
    color: ${m.fg};
    color: ${m.fgName};
  }

  ${w} popover.menu modelbutton:disabled,
  ${w} popover.menu modelbutton:disabled label,
  ${w} popover.menu modelbutton:disabled .accelerator {
    color: ${m.dim};
  }

  ${w} popover modelbutton:hover,
  ${w} popover modelbutton:selected,
  ${w} popover listview > row:hover,
  ${w} popover listview > row:selected,
  ${w} menuitem:hover {
    background-color: ${m.hover};
  }
}
`;
}

// selection: {dark: id|BASE|STOCK, light: id|STOCK}
export function buildCss(css, themes, selection) {
    const lines = css.split('\n');
    const drop = new Set();
    for (const t of themes) {
        if (selection[t.scheme] === t.id) {
            drop.add(t.start);
            drop.add(t.end);
        }
    }
    const kept = lines.filter((_, i) => !drop.has(i));
    const stock = ['dark', 'light'].filter(s => selection[s] === STOCK);
    if (!stock.length || !themes.length)
        return kept.join('\n');

    // base = everything before the first theme's header comment
    let baseEnd = Math.min(...themes.map(t => t.start));
    while (baseEnd > 0 && !lines[baseEnd].startsWith('/* ===='))
        baseEnd--;
    const kept2 = lines.map((l, i) => ({l, i})).filter(x => !drop.has(x.i));
    const base = kept2.filter(x => x.i < baseEnd).map(x => x.l).join('\n');
    const rest = kept2.filter(x => x.i >= baseEnd).map(x => x.l).join('\n');
    let out = base;
    for (const s of stock)
        out = stockify(out, s);
    return `${out}\n${rest}\n${stock.map(stockMenuCss).join('')}`;
}
