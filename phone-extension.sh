#!/usr/bin/env bash
set -e
EXT="$HOME/.local/share/gnome-shell/extensions/phonecall@local"

gnome-extensions disable phonecall@local 2>/dev/null || true
rm -rf "$EXT"
rm -f "$HOME/.local/bin/call" "$HOME/.config/phonecall-position"
mkdir -p "$EXT" "$HOME/.local/bin"

cat > "$HOME/.local/bin/call" <<'__END__'
#!/usr/bin/python3
import json, os, re, subprocess, sys, time
from gi.repository import Gio, GLib

TEL = 'org.pipewire.Telephony'
CACHE = os.path.expanduser('~/.cache/phonecall')
BOOK = CACHE + '/contacts.json'
bus = Gio.bus_get_sync(Gio.BusType.SESSION)

def dbus(name, path, iface, method, sig=None, args=()):
    params = GLib.Variant(sig, args) if sig else None
    r = bus.call_sync(name, path, iface, method, params, None, 0, 60000, None)
    return r.unpack()

def objects(path):
    return dbus(TEL, path, 'org.freedesktop.DBus.ObjectManager', 'GetManagedObjects')[0]

def gateway():
    for path, ifaces in objects('/org/pipewire/Telephony').items():
        if TEL + '.AudioGateway1' in ifaces:
            return path, ifaces[TEL + '.AudioGateway1']
    sys.exit('الموبايل مش متوصل بالبلوتوث')

def sync():
    addr = gateway()[1]['Address']
    os.makedirs(CACHE, exist_ok=True)
    vcf = CACHE + '/contacts.vcf'
    if os.path.exists(vcf):
        os.remove(vcf)
    ob = 'org.bluez.obex'
    session = dbus(ob, '/org/bluez/obex', ob + '.Client1', 'CreateSession',
                   '(sa{sv})', (addr, {'Target': GLib.Variant('s', 'PBAP')}))[0]
    pb = ob + '.PhonebookAccess1'
    dbus(ob, session, pb, 'Select', '(ss)', ('int', 'pb'))
    transfer = dbus(ob, session, pb, 'PullAll', '(sa{sv})',
                    (vcf, {'Format': GLib.Variant('s', 'vcard30')}))[0]
    for _ in range(240):
        time.sleep(0.5)
        try:
            status = dbus(ob, transfer, 'org.freedesktop.DBus.Properties', 'Get',
                          '(ss)', (ob + '.Transfer1', 'Status'))[0]
        except GLib.Error:
            break
        if status == 'error':
            sys.exit('فشل سحب الأسماء، وافق على مشاركة جهات الاتصال من الموبايل')
        if status == 'complete':
            break
    if not os.path.exists(vcf):
        sys.exit('ماوصلش ملف الأسماء')
    text = re.sub(r'\r?\n[ \t]', '', open(vcf, encoding='utf-8', errors='replace').read())
    book, name = [], ''
    for line in text.splitlines():
        key, _, value = line.partition(':')
        key = key.split(';')[0].split('.')[-1].upper()
        if key == 'FN':
            name = value.strip()
        elif key == 'TEL':
            number = re.sub(r'[^0-9+*#]', '', value)
            if name and number and [name, number] not in book:
                book.append([name, number])
        elif key == 'END':
            name = ''
    json.dump(sorted(book), open(BOOK, 'w', encoding='utf-8'), ensure_ascii=False)
    print(f'تم حفظ {len(book)} رقم')

def resolve(query):
    number = re.sub(r'[ \-()]', '', query)
    if not re.fullmatch(r'[0-9+*#]+', number):
        if not os.path.exists(BOOK):
            sys.exit('شغّل الأول: call sync')
        hits = [c for c in json.load(open(BOOK, encoding='utf-8'))
                if query.casefold() in c[0].casefold()]
        if not hits:
            sys.exit('مفيش اسم مطابق')
        if len(hits) > 1:
            for i, (n, t) in enumerate(hits, 1):
                print(i, n, t)
            try:
                hits = [hits[int(input('اختار رقم: ')) - 1]]
            except (ValueError, IndexError, EOFError):
                sys.exit('اختيار غلط')
        number = hits[0][1]
    return number

def sms(to, text):
    number = resolve(to)
    addr = gateway()[1]['Address']
    os.makedirs(CACHE, exist_ok=True)
    msg = f'BEGIN:MSG\r\n{text}\r\nEND:MSG\r\n'
    lines = ['BEGIN:BMSG', 'VERSION:1.0', 'STATUS:UNREAD', 'TYPE:SMS_GSM',
             'FOLDER:telecom/msg/outbox', 'BEGIN:BENV', 'BEGIN:VCARD', 'VERSION:2.1',
             'N:', 'TEL:' + number, 'END:VCARD', 'BEGIN:BBODY', 'CHARSET:UTF-8',
             f'LENGTH:{len(msg.encode())}']
    path = CACHE + '/message.bmsg'
    with open(path, 'w', encoding='utf-8', newline='') as out:
        out.write('\r\n'.join(lines) + '\r\n' + msg + 'END:BBODY\r\nEND:BENV\r\nEND:BMSG\r\n')
    ob = 'org.bluez.obex'
    session = dbus(ob, '/org/bluez/obex', ob + '.Client1', 'CreateSession',
                   '(sa{sv})', (addr, {'Target': GLib.Variant('s', 'MAP')}))[0]
    dbus(ob, session, ob + '.MessageAccess1', 'SetFolder', '(s)', ('telecom/msg',))
    dbus(ob, session, ob + '.MessageAccess1', 'PushMessage', '(ssa{sv})',
         (path, 'outbox', {'Charset': GLib.Variant('s', 'utf8')}))
    time.sleep(5)
    print('اتبعت طلب الإرسال للموبايل')

def dial(query):
    number = resolve(query)
    dbus(TEL, gateway()[0], TEL + '.AudioGateway1', 'Dial', '(s)', (number,))

def pactl(*args):
    try:
        r = subprocess.run(['pactl', *args], capture_output=True, text=True)
    except FileNotFoundError:
        sys.exit('pactl مش موجود، سطبه: sudo apt install pulseaudio-utils')
    if r.returncode:
        sys.exit(f'pactl {args[0]}: {r.stderr.strip()}')
    return r.stdout.strip()

def echo(on):
    saved = CACHE + '/audio.json'
    loaded = [l.split()[0] for l in pactl('list', 'short', 'modules').splitlines()
              if 'phone_ec_source' in l]
    if on and not loaded:
        os.makedirs(CACHE, exist_ok=True)
        json.dump([pactl('get-default-source'), pactl('get-default-sink')], open(saved, 'w'))
        pactl('load-module', 'module-echo-cancel', 'aec_method=webrtc',
              'source_name=phone_ec_source', 'sink_name=phone_ec_sink')
        pactl('set-default-source', 'phone_ec_source')
        pactl('set-default-sink', 'phone_ec_sink')
    elif not on and loaded:
        if os.path.exists(saved):
            source, sink = json.load(open(saved))
            pactl('set-default-source', source)
            pactl('set-default-sink', sink)
        for module in loaded:
            pactl('unload-module', module)

def main():
    args = sys.argv[1:]
    if not args:
        sys.exit('call <رقم أو اسم> | call sync | call answer | call hangup')
    if args[0] == 'echo':
        echo(args[1:] == ['on'])
    elif args[0] == 'sync':
        sync()
    elif args[0] == 'hangup':
        dbus(TEL, gateway()[0], TEL + '.AudioGateway1', 'HangupAll')
    elif args[0] == 'answer':
        for path, ifaces in objects(gateway()[0]).items():
            if ifaces.get(TEL + '.Call1', {}).get('State') == 'incoming':
                dbus(TEL, path, TEL + '.Call1', 'Answer')
    elif args[0] == 'sms' and len(args) > 2:
        sms(args[1], ' '.join(args[2:]))
    else:
        dial(' '.join(args))

try:
    main()
except GLib.Error as e:
    sys.exit(e.message)
__END__

cat > "$EXT/metadata.json" <<'__END__'
{
  "uuid": "phonecall@local",
  "name": "Phone Calls",
  "description": "Call from your Android phone over Bluetooth",
  "shell-version": ["50"],
  "session-modes": ["user", "unlock-dialog"]
}
__END__

cat > "$EXT/stylesheet.css" <<'__END__'
.phone-card { spacing: 8px; min-width: 260px; }
.phone-title { font-weight: bold; }
.phone-row-button { padding: 4px 8px; border-radius: 8px; }
.phone-row-button:hover { background-color: rgba(255,255,255,0.18); }
.phone-button { padding: 8px; border-radius: 8px; font-weight: bold; }
.phone-answer { background-color: #1f3320 !important; color: #7fd18a !important; }
.phone-answer:hover { background-color: #2b472c !important; }
.phone-reject { background-color: #3d2022 !important; color: #f09595 !important; }
.phone-reject:hover { background-color: #552c2f !important; }
__END__

cat > "$EXT/extension.js" <<'__END__'
import Clutter from 'gi://Clutter';
import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import St from 'gi://St';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import * as MessageTray from 'resource:///org/gnome/shell/ui/messageTray.js';
import * as PanelMenu from 'resource:///org/gnome/shell/ui/panelMenu.js';
import * as PopupMenu from 'resource:///org/gnome/shell/ui/popupMenu.js';

const TEL = 'org.pipewire.Telephony';
const CLI = GLib.get_home_dir() + '/.local/bin/call';
const POS = GLib.get_user_config_dir() + '/phonecall-position';
const BOOK = GLib.get_user_cache_dir() + '/phonecall/contacts.json';

export default class PhoneExtension extends Extension {
    enable() {
        this._button = new PanelMenu.Button(0.5, 'Phone');
        this._button.add_child(new St.Icon({icon_name: 'call-start-symbolic', style_class: 'system-status-icon'}));
        const menu = this._button.menu;

        this._card = new PopupMenu.PopupMenuSection();
        menu.addMenuItem(this._card);
        this._main = new PopupMenu.PopupMenuSection();
        menu.addMenuItem(this._main);

        this._entry = new St.Entry({hint_text: 'اسم أو رقم', can_focus: true, x_expand: true});
        this._main.addMenuItem(this._holder(this._entry));
        this._results = new PopupMenu.PopupMenuSection();
        this._main.addMenuItem(this._results);
        this._main.addMenuItem(new PopupMenu.PopupSeparatorMenuItem());
        this._main.addAction('تحديث الأسماء', () => this._run(['sync'], () => this._load()));

        this._entry.clutter_text.connect('text-changed', () => this._search());
        this._entry.clutter_text.connect('activate', () => {
            const text = this._entry.get_text().trim();
            const hit = this._matches(text)[0];
            if (/^[0-9+*# ]+$/.test(text))
                this._dial(text, text);
            else if (hit)
                this._dial(hit[0], hit[1]);
        });

        Main.panel.addToStatusArea(this.uuid, this._button);
        if (GLib.file_test(POS, GLib.FileTest.EXISTS))
            this._move(new TextDecoder().decode(GLib.file_get_contents(POS)[1]));
        this._monitor = Gio.File.new_for_path(POS).monitor_file(Gio.FileMonitorFlags.NONE, null);
        this._monitor.connect('changed', () => {
            if (GLib.file_test(POS, GLib.FileTest.EXISTS))
                this._move(new TextDecoder().decode(GLib.file_get_contents(POS)[1]));
        });
        this._load();
        this._calls = new Map();
        this._sessionId = Main.sessionMode.connect('updated', () => this._syncLock());
        this._syncLock();
        this._subscribe();
    }

    _syncLock() {
        const locked = Main.sessionMode.isLocked;
        this._button.container.visible = !locked;
        if (locked)
            this._button.menu.close();
    }

    _nameOf(number) {
        return this._contacts.find(([, t]) =>
            number && t.slice(-10) === number.slice(-10))?.[0];
    }

    _notifyMissed({number}) {
        if (!this._source) {
            this._source = new MessageTray.Source({title: 'الموبايل', iconName: 'call-missed-symbolic'});
            this._source.connect('destroy', () => (this._source = null));
            Main.messageTray.add(this._source);
        }
        const name = this._nameOf(number);
        const who = name ? `${name} (${number})` : number || 'رقم غير معروف';
        const time = GLib.DateTime.new_now_local().format('%H:%M');
        const notification = new MessageTray.Notification({
            source: this._source,
            title: 'مكالمة فائتة',
            body: `${who} - ${time}`,
            iconName: 'call-missed-symbolic',
        });
        if (number) {
            notification.addAction('معاودة الاتصال', () => {
                if (!Main.sessionMode.isLocked)
                    this._dial(name ?? number, number);
            });
        }
        this._source.addNotification(notification);
    }

    _subscribe() {
        const om = 'org.freedesktop.DBus.ObjectManager';
        const listen = (iface, signal, fn) => Gio.DBus.session.signal_subscribe(TEL, iface, signal,
            null, null, Gio.DBusSignalFlags.NONE,
            (_c, _s, path, _i, _n, params) => fn(path, params.recursiveUnpack()));
        this._subs = [
            listen(om, 'InterfacesAdded', (_p, [path, data]) => {
                const call = data[`${TEL}.Call1`];
                if (!call)
                    return;
                const number = call.LineIdentification;
                const name = this._nameOf(number);
                if (call.State === 'incoming' || call.State === 'waiting')
                    this._calls.set(path, {number, missed: true});
                this._showCall(name ?? this._call?.name ?? number ?? 'رقم غير معروف', call.State, path);
                if (call.State === 'incoming')
                    global.display.get_sound_player().play_from_theme('phone-incoming-call', 'call', null);
            }),
            listen(om, 'InterfacesRemoved', (_p, [path]) => {
                const info = this._calls.get(path);
                this._calls.delete(path);
                if (info?.missed)
                    this._notifyMissed(info);
                if (this._call?.path === path)
                    this._endCall();
            }),
            listen('org.freedesktop.DBus.Properties', 'PropertiesChanged', (path, [, changed]) => {
                const info = this._calls.get(path);
                if (info && changed.State === 'active')
                    info.missed = false;
                if (info && changed.LineIdentification)
                    info.number = changed.LineIdentification;
                if (this._call?.path === path && changed.State)
                    this._showCall(this._call.name, changed.State, path);
            }),
        ];
    }

    _holder(child) {
        const item = new PopupMenu.PopupBaseMenuItem({reactive: false, can_focus: false});
        item.add_child(child);
        return item;
    }

    _textButton(label, style, action) {
        const b = new St.Button({label, style_class: `phone-button ${style}`, x_expand: true, can_focus: true});
        b.connect('clicked', action);
        return b;
    }

    _iconButton(icon, action) {
        const b = new St.Button({style_class: 'phone-row-button', can_focus: true,
            child: new St.Icon({icon_name: icon, icon_size: 16})});
        b.connect('clicked', action);
        return b;
    }

    _matches(text) {
        const q = text.toLowerCase();
        return q ? this._contacts.filter(([n, t]) => n.toLowerCase().includes(q) || t.includes(q)).slice(0, 7) : [];
    }

    _search() {
        this._results.removeAll();
        for (const [name, number] of this._matches(this._entry.get_text().trim())) {
            const item = new PopupMenu.PopupBaseMenuItem({activate: false});
            item.add_child(new St.Label({text: `${name}  ${number}`, x_expand: true,
                y_align: Clutter.ActorAlign.CENTER}));
            const icons = [
                this._iconButton('mail-unread-symbolic', () => this._compose(name, number)),
                this._iconButton('call-start-symbolic', () => this._dial(name, number)),
            ];
            icons.forEach(b => {
                b.opacity = 0;
                item.add_child(b);
            });
            item.connect('notify::active', () => icons.forEach(b => (b.opacity = item.active ? 255 : 0)));
            this._results.addMenuItem(item);
        }
    }

    _compose(name, number) {
        this._results.removeAll();
        const row = new St.BoxLayout({x_expand: true, style_class: 'phone-card'});
        const entry = new St.Entry({hint_text: `رسالة إلى ${name}`, can_focus: true, x_expand: true});
        const send = () => {
            const text = entry.get_text().trim();
            if (!text)
                return;
            this._run(['sms', number, text]);
            this._results.removeAll();
            this._button.menu.close();
        };
        row.add_child(entry);
        row.add_child(this._iconButton('mail-send-symbolic', send));
        entry.clutter_text.connect('activate', send);
        this._results.addMenuItem(this._holder(row));
        entry.grab_key_focus();
    }

    _dial(name, number) {
        this._showCall(name, 'dialing', null);
        this._run([number], null, () => this._endCall());
    }

    _showCall(name, state, path) {
        const since = state === 'active' || state === 'held'
            ? this._call?.since ?? GLib.get_monotonic_time() : null;
        this._call = {name, path, since};
        if (!this._ec) {
            this._ec = true;
            this._run(['echo', 'on']);
        }
        this._stopTimer();
        this._card.removeAll();
        this._main.actor.hide();

        const box = new St.BoxLayout({orientation: Clutter.Orientation.VERTICAL,
            style_class: 'phone-card', x_expand: true});
        const title = {incoming: 'مكالمة واردة', waiting: 'مكالمة منتظرة',
            dialing: 'جاري الاتصال', alerting: 'بيرن...'}[state] ?? 'المكالمة شغالة';
        box.add_child(new St.Label({text: title, style_class: 'phone-title'}));
        box.add_child(new St.Label({text: name}));
        if (since) {
            const clock = new St.Label();
            const tick = () => {
                const s = Math.floor((GLib.get_monotonic_time() - since) / 1000000);
                clock.text = `${String(Math.floor(s / 60)).padStart(2, '0')}:${String(s % 60).padStart(2, '0')}`;
                return GLib.SOURCE_CONTINUE;
            };
            tick();
            this._timer = GLib.timeout_add_seconds(GLib.PRIORITY_DEFAULT, 1, tick);
            box.add_child(clock);
        }
        const buttons = new St.BoxLayout({style_class: 'phone-card', x_expand: true});
        const act = method => Gio.DBus.session.call(TEL, path, `${TEL}.Call1`, method,
            null, null, Gio.DBusCallFlags.NONE, -1, null, null);
        const incoming = state === 'incoming';
        if (incoming)
            buttons.add_child(this._textButton('رد', 'phone-answer', () => act('Answer')));
        buttons.add_child(this._textButton(incoming ? 'رفض' : 'إنهاء المكالمة', 'phone-reject', () => {
            const info = this._calls.get(path);
            if (info)
                info.missed = false;
            if (path)
                act('Hangup');
            else
                this._run(['hangup']);
            this._endCall();
        }));
        box.add_child(buttons);
        this._card.addMenuItem(this._holder(box));
        if (!Main.sessionMode.isLocked)
            this._button.menu.open();
    }

    _stopTimer() {
        if (this._timer)
            GLib.source_remove(this._timer);
        this._timer = null;
    }

    _echoOff() {
        if (this._ec)
            this._run(['echo', 'off']);
        this._ec = false;
    }

    _endCall() {
        this._echoOff();
        this._stopTimer();
        this._call = null;
        this._card.removeAll();
        this._main.actor.show();
        this._button.menu.close();
    }

    _move(box) {
        const target = {left: Main.panel._leftBox, center: Main.panel._centerBox,
            right: Main.panel._rightBox}[box];
        if (!target)
            return;
        const actor = this._button.container;
        actor.get_parent()?.remove_child(actor);
        target.insert_child_at_index(actor, box === 'right' ? 0 : -1);
    }

    _load() {
        try {
            const [, bytes] = GLib.file_get_contents(BOOK);
            this._contacts = JSON.parse(new TextDecoder().decode(bytes));
        } catch {
            this._contacts = [];
        }
    }

    _run(args, done, failed) {
        const proc = Gio.Subprocess.new([CLI, ...args],
            Gio.SubprocessFlags.STDOUT_PIPE | Gio.SubprocessFlags.STDERR_PIPE);
        proc.communicate_utf8_async(null, null, (p, res) => {
            const [, out, err] = p.communicate_utf8_finish(res);
            if (!p.get_successful()) {
                console.warn(`phonecall ${args[0]}: ${err.trim()}`);
                if (args[0] !== 'echo')
                    Main.notify('الموبايل', err.trim().split('\n').pop());
                failed?.();
            } else if (out.trim()) {
                Main.notify('الموبايل', out.trim());
                done?.();
            }
        });
    }

    disable() {
        Main.sessionMode.disconnect(this._sessionId);
        this._source?.destroy();
        this._calls.clear();
        this._monitor.cancel();
        this._monitor = null;
        this._subs.forEach(id => Gio.DBus.session.signal_unsubscribe(id));
        this._echoOff();
        this._stopTimer();
        this._call = null;
        this._button.destroy();
        this._button = null;
    }
}
__END__

cat > "$EXT/prefs.js" <<'__END__'
import Adw from 'gi://Adw';
import GLib from 'gi://GLib';
import Gtk from 'gi://Gtk';
import {ExtensionPreferences} from 'resource:///org/gnome/Shell/Extensions/js/extensions/prefs.js';

const POS = GLib.get_user_config_dir() + '/phonecall-position';
const BOXES = ['right', 'center', 'left'];

export default class PhonePrefs extends ExtensionPreferences {
    fillPreferencesWindow(window) {
        const page = new Adw.PreferencesPage();
        const group = new Adw.PreferencesGroup();
        const row = new Adw.ComboRow({
            title: 'مكان الأيقونة',
            model: Gtk.StringList.new(['يمين', 'وسط', 'شمال']),
        });
        if (GLib.file_test(POS, GLib.FileTest.EXISTS)) {
            const saved = new TextDecoder().decode(GLib.file_get_contents(POS)[1]);
            row.selected = Math.max(0, BOXES.indexOf(saved));
        }
        row.connect('notify::selected', () => GLib.file_set_contents(POS, BOXES[row.selected]));
        group.add(row);
        page.add(group);
        window.add(page);
    }
}
__END__

chmod +x "$HOME/.local/bin/call"
grep -qs '.local/bin' "$HOME/.zshrc" || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.zshrc"
echo "تم. اعمل Log out وادخل تاني، وبعدين: gnome-extensions enable phonecall@local && call sync"
