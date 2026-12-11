import GLib from 'gi://GLib';
import Gio from 'gi://Gio';
import {parseThemes, buildCss, STOCK, BASE} from './engine.js';

const dec = new TextDecoder();
const enc = new TextEncoder();

const CONF = GLib.build_filenamev([GLib.get_user_config_dir(), 'gtk4-theme-switcher']);
const P = {
    dir: CONF,
    source: GLib.build_filenamev([CONF, 'source.css']),
    state: GLib.build_filenamev([CONF, 'state.json']),
    live: GLib.build_filenamev([GLib.get_user_config_dir(), 'gtk-4.0', 'gtk.css']),
    backup: GLib.build_filenamev([GLib.get_user_config_dir(), 'gtk-4.0', 'gtk.css.before-theme-switcher']),
};
let bundled = null;

export const paths = () => P;

const read = path => dec.decode(GLib.file_get_contents(path)[1]);
const write = (path, text) => GLib.file_set_contents(path, enc.encode(text));
const exists = path => GLib.file_test(path, GLib.FileTest.EXISTS);
const copy = (from, to) => Gio.File.new_for_path(from).copy(
    Gio.File.new_for_path(to), Gio.FileCopyFlags.OVERWRITE, null, null);

// Call once (extension enable / prefs open). Never changes your live gtk.css.
export function setup(extPath) {
    bundled = GLib.build_filenamev([extPath, 'gtk-source.css']);
    GLib.mkdir_with_parents(CONF, 0o755);
    GLib.mkdir_with_parents(GLib.path_get_dirname(P.live), 0o755);
    if (!exists(P.source)) {
        copy(bundled, P.source);
    } else if (!read(P.source).includes('gtk-source-version: 2')) {
        // Old copy (still has Sand cream): keep it as a backup and use the new file.
        copy(P.source, `${P.source}.old-v1`);
        copy(bundled, P.source);
    }
    if (exists(P.live) && !exists(P.backup))
        copy(P.live, P.backup);
    if (!exists(P.state))
        write(P.state, JSON.stringify({dark: null, light: null}));
}

export function getThemes() {
    return parseThemes(read(P.source));
}

export function getState() {
    let s = {};
    try {
        s = JSON.parse(read(P.state));
    } catch (e) {
        s = {};
    }
    const themes = getThemes();
    // Anything unset / unknown falls back to "Ubuntu original" (the default).
    const ok = (scheme, id) => {
        if (id === STOCK || (scheme === 'dark' && id === BASE))
            return id;
        return themes.some(t => t.scheme === scheme && t.id === id) ? id : STOCK;
    };
    return {dark: ok('dark', s.dark), light: ok('light', s.light)};
}

export function apply() {
    const css = read(P.source);
    write(P.live, buildCss(css, parseThemes(css), getState()));
}

// scheme: 'dark' | 'light', id: theme name, STOCK (Ubuntu original) or BASE (dark brown)
export function select(scheme, id) {
    const s = getState();
    s[scheme] = id;
    write(P.state, JSON.stringify(s));
    apply();
}

// Put the original file back (your edited copy is kept as source.css.bak) and clear selections.
export function reset() {
    if (exists(P.source))
        copy(P.source, `${P.source}.bak`);
    copy(bundled, P.source);
    write(P.state, JSON.stringify({dark: null, light: null}));
    apply();
}

export function watchState(callback) {
    const monitor = Gio.File.new_for_path(P.state).monitor_file(Gio.FileMonitorFlags.NONE, null);
    let pending = 0;
    const handler = monitor.connect('changed', () => {
        if (pending)
            return;
        pending = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 150, () => {
            pending = 0;
            callback();
            return GLib.SOURCE_REMOVE;
        });
    });
    return {
        cancel() {
            if (pending)
                GLib.source_remove(pending);
            pending = 0;
            monitor.disconnect(handler);
            monitor.cancel();
        },
    };
}
