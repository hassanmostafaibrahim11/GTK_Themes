import Adw from 'gi://Adw';
import Gtk from 'gi://Gtk';
import Gdk from 'gi://Gdk';
import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import {ExtensionPreferences} from 'resource:///org/gnome/Shell/Extensions/js/extensions/prefs.js';
import * as Core from './core.js';
import {STOCK, BASE} from './engine.js';

export default class ThemeSwitcherPrefs extends ExtensionPreferences {
    fillPreferencesWindow(window) {
        this._window = window;
        window.set_default_size(560, 780);
        window.connect('close-request', () => this._dropCss());
        Core.setup(this.path);
        this._build();
    }

    _dropCss() {
        if (this._css) {
            Gtk.StyleContext.remove_provider_for_display(Gdk.Display.get_default(), this._css);
            this._css = null;
        }
        return false;
    }

    _toast(text) {
        this._window.add_toast(new Adw.Toast({title: text, timeout: 3}));
    }

    _build() {
        this._dropCss();
        if (this._page)
            this._window.remove(this._page);

        const page = new Adw.PreferencesPage({title: 'Themes', icon_name: 'preferences-desktop-theme-symbolic'});
        this._page = page;

        let themes, state;
        try {
            themes = Core.getThemes();
            state = Core.getState();
        } catch (e) {
            logError(e);
            const g = new Adw.PreferencesGroup({title: 'Could not read the themes file', description: e.message});
            page.add(g);
            this._window.add(page);
            return;
        }

        // one CSS provider for all colour swatches
        let css = '.tsw { border-radius: 9px; box-shadow: inset 0 0 0 1px alpha(currentColor, 0.2); }\n' +
            '.tsw-base-dark { background-image: linear-gradient(90deg, #4e3221, #1e120c); }\n' +
            '.tsw-stock-dark { background-image: linear-gradient(90deg, #2b2b2b, #1e1e1e); }\n' +
            '.tsw-stock-light { background-image: linear-gradient(90deg, #ffffff, #ececec); }\n';
        themes.forEach((t, i) => {
            if (t.colors.length >= 2)
                css += `.tsw-${i} { background-image: linear-gradient(90deg, ${t.colors.join(', ')}); }\n`;
        });
        this._css = new Gtk.CssProvider();
        this._css.load_from_string(css);
        Gtk.StyleContext.add_provider_for_display(
            Gdk.Display.get_default(), this._css, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION);

        const groups = [
            ['dark', 'Dark themes'],
            ['light', 'Light themes'],
        ];
        for (const [scheme, title] of groups) {
            const group = new Adw.PreferencesGroup({
                title,
                description: scheme === 'dark'
                    ? 'Used when the system is in dark mode.'
                    : 'Used when the system is in light mode.',
            });
            let first = null;
            const addRow = (id, label, subtitle, swatchClass) => {
                const row = new Adw.ActionRow({title: label, subtitle: subtitle ?? ''});
                const check = new Gtk.CheckButton({valign: Gtk.Align.CENTER});
                if (first)
                    check.set_group(first);
                else
                    first = check;
                check.set_active(state[scheme] === id);
                row.add_prefix(check);
                row.set_activatable_widget(check);
                if (swatchClass) {
                    const sw = new Gtk.Box({valign: Gtk.Align.CENTER, css_classes: ['tsw', swatchClass]});
                    sw.set_size_request(84, 26);
                    row.add_suffix(sw);
                }
                check.connect('toggled', () => {
                    if (!check.get_active())
                        return;
                    try {
                        Core.select(scheme, id);
                        this._toast('Applied. Reopen running apps to see the change.');
                    } catch (e) {
                        logError(e);
                        this._toast(`Failed to apply: ${e.message}`);
                    }
                });
                group.add(row);
            };
            addRow(STOCK, scheme === 'dark' ? 'Ubuntu original (dark)' : 'Ubuntu original (light)',
                'Default: plain stock look, no customisation', `tsw-stock-${scheme}`);
            if (scheme === 'dark')
                addRow(BASE, 'Dark brown', 'The brown look of the base file', 'tsw-base-dark');
            themes.forEach((t, i) => {
                if (t.scheme === scheme)
                    addRow(t.id, t.label, t.subtitle, t.colors.length >= 2 ? `tsw-${i}` : null);
            });
            page.add(group);
        }

        const tools = new Adw.PreferencesGroup({title: 'File'});
        const mkRow = (title, subtitle, label, handler) => {
            const row = new Adw.ActionRow({title, subtitle});
            const btn = new Gtk.Button({label, valign: Gtk.Align.CENTER});
            btn.connect('clicked', handler);
            row.add_suffix(btn);
            tools.add(row);
        };
        mkRow('Edit themes file', Core.paths().source, 'Open', () => {
            try {
                Gio.AppInfo.launch_default_for_uri(GLib.filename_to_uri(Core.paths().source, null), null);
            } catch (e) {
                this._toast(`Could not open the file: ${e.message}`);
            }
        });
        mkRow('Reload themes', 'After editing the file or adding themes', 'Reload', () => {
            this._build();
        });
        mkRow('Restore original file', 'Restores the file shipped with the extension (your edited copy is kept as source.css.bak)', 'Restore', () => {
            const dlg = new Adw.AlertDialog({
                heading: 'Restore the original file?',
                body: 'This clears any selected theme and returns to the default look.',
            });
            dlg.add_response('cancel', 'Cancel');
            dlg.add_response('reset', 'Restore');
            dlg.set_response_appearance('reset', Adw.ResponseAppearance.DESTRUCTIVE);
            dlg.choose(this._window, null, (d, res) => {
                if (d.choose_finish(res) !== 'reset')
                    return;
                try {
                    Core.reset();
                    this._build();
                    this._toast('Original file restored.');
                } catch (e) {
                    logError(e);
                    this._toast(`Restore failed: ${e.message}`);
                }
            });
        });
        page.add(tools);

        this._window.add(page);
    }
}
