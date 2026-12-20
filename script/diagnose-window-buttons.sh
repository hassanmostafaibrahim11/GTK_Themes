#!/usr/bin/env bash
# Collects what decides whether window buttons are drawn. Changes NOTHING.
# Run it while LibreOffice (or any app without buttons) is OPEN.
out="$HOME/wbtn-report.txt"
{
echo "### session"
echo "XDG_SESSION_TYPE=$XDG_SESSION_TYPE  DESKTOP=$XDG_CURRENT_DESKTOP"
gnome-shell --version 2>/dev/null
echo; echo "### gsettings"
for k in "org.gnome.desktop.wm.preferences button-layout" \
         "org.gnome.desktop.interface gtk-theme" \
         "org.gnome.desktop.interface color-scheme" \
         "org.gnome.mutter experimental-features"; do
  printf '%s = ' "$k"; gsettings get $k 2>&1
done
echo; echo "### gtk settings / css files"
for f in ~/.config/gtk-3.0/settings.ini ~/.config/gtk-4.0/settings.ini; do
  echo "--- $f"; cat "$f" 2>&1 | head -20
done
for f in ~/.config/gtk-3.0/gtk.css; do
  echo "--- $f"; [ -f "$f" ] && (wc -l "$f"; grep -n -i 'titlebutton\|headerbar\|decoration\|windowcontrols' "$f" | head -20) || echo "(none)"
done
echo; echo "### LibreOffice"
dpkg -l 2>/dev/null | grep -i 'libreoffice-\(gtk\|kf\|qt\|gnome\|core\)' | awk '{print $2, $3}'
snap list 2>/dev/null | grep -i office
flatpak list 2>/dev/null | grep -i office
pid=$(pgrep -f soffice.bin | head -1)
if [ -n "$pid" ]; then
  echo "soffice pid=$pid"
  tr '\0' '\n' < /proc/$pid/environ 2>/dev/null | grep -E '^(GDK_|GTK_|QT_|SAL_|WAYLAND_DISPLAY|DISPLAY|XDG_SESSION_TYPE)' 
  echo "--- is it an X11 (Xwayland) client?"; command -v xlsclients >/dev/null && xlsclients | grep -i office || echo "(not listed by xlsclients -> native Wayland, or xlsclients missing)"
fi
echo; echo "### installed shell extensions that touch windows/titlebars"
gnome-extensions list --enabled 2>/dev/null
} > "$out" 2>&1
cat "$out"
echo; echo "Saved to $out - paste it here."
