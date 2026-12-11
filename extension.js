import GObject from 'gi://GObject';
import St from 'gi://St';
import Gio from 'gi://Gio';
import Clutter from 'gi://Clutter';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import * as PanelMenu from 'resource:///org/gnome/shell/ui/panelMenu.js';
import * as PopupMenu from 'resource:///org/gnome/shell/ui/popupMenu.js';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Core from './core.js';
import {STOCK, BASE} from './engine.js';

const Indicator = GObject.registerClass(
class ThemeSwitcherIndicator extends PanelMenu.Button {
    _init(extension) {
        super._init(0.0, 'hassanoof themes');
        this._extension = extension;
        this.add_child(new St.Icon({
            gicon: Gio.icon_new_for_string(`${extension.path}/icons/tshirt-symbolic.svg`),
            style_class: 'system-status-icon',
        }));
        this.rebuild();
    }

    _swatch(colors) {
        const first = colors[0];
        const last = colors[colors.length - 1];
        return new St.Widget({
            y_align: Clutter.ActorAlign.CENTER,
            style: `width: 44px; height: 14px; border-radius: 7px; ` +
                `background-gradient-direction: horizontal; ` +
                `background-gradient-start: ${first}; background-gradient-end: ${last}; ` +
                `border: 1px solid rgba(128, 128, 128, 0.45);`,
        });
    }

    rebuild() {
        this.menu.removeAll();
        let themes, state;
        try {
            themes = Core.getThemes();
            state = Core.getState();
        } catch (e) {
            logError(e);
            this.menu.addMenuItem(new PopupMenu.PopupMenuItem('Could not read the themes file', {reactive: false}));
            return;
        }

        const groups = [
            ['dark', 'Dark themes'],
            ['light', 'Light themes'],
        ];
        const stockInfo = {
            dark: ['Ubuntu original (dark)', ['#2b2b2b', '#1e1e1e']],
            light: ['Ubuntu original (light)', ['#ffffff', '#ececec']],
        };
        for (const [scheme, title] of groups) {
            this.menu.addMenuItem(new PopupMenu.PopupSeparatorMenuItem(title));
            const add = (id, label, colors) => {
                const item = new PopupMenu.PopupMenuItem(label);
                item.setOrnament(state[scheme] === id
                    ? PopupMenu.Ornament.DOT : PopupMenu.Ornament.NONE);
                if (colors && colors.length >= 2)
                    item.add_child(this._swatch(colors));
                item.connect('activate', () => {
                    try {
                        Core.select(scheme, id);
                    } catch (e) {
                        logError(e);
                        Main.notify('hassanoof themes', `Failed to apply: ${e.message}`);
                    }
                });
                this.menu.addMenuItem(item);
            };
            add(STOCK, stockInfo[scheme][0], stockInfo[scheme][1]);
            if (scheme === 'dark')
                add(BASE, 'Dark brown', ['#4e3221', '#1e120c']);
            for (const t of themes.filter(x => x.scheme === scheme))
                add(t.id, t.label, t.colors);
        }

        this.menu.addMenuItem(new PopupMenu.PopupSeparatorMenuItem());
        const settings = new PopupMenu.PopupMenuItem('Settings…');
        settings.connect('activate', () => this._extension.openPreferences());
        this.menu.addMenuItem(settings);
    }
});

export default class ThemeSwitcherExtension extends Extension {
    enable() {
        Core.setup(this.path);
        this._indicator = new Indicator(this);
        Main.panel.addToStatusArea(this.uuid, this._indicator);
        this._watch = Core.watchState(() => this._indicator?.rebuild());
    }

    disable() {
        this._watch?.cancel();
        this._watch = null;
        this._indicator?.destroy();
        this._indicator = null;
    }
}
