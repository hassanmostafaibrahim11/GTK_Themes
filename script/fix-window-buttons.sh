#!/usr/bin/env bash
# Show window buttons (minimize / maximize / close) for every app: apt, snap, flatpak, GTK3, GTK4.
# Safe to run more than once. Backups are kept as *.bak-wbtn.
set -u
LAYOUT="appmenu:minimize,maximize,close"

echo "== before =="
gsettings get org.gnome.desktop.wm.preferences button-layout 2>/dev/null || true
gsettings get org.gnome.desktop.interface gtk-theme 2>/dev/null || true
echo "session: ${XDG_SESSION_TYPE:-unknown}"

# 1) system-wide setting (read by GNOME Shell/mutter, GTK3, GTK4 apps, and snaps through dconf)
gsettings set org.gnome.desktop.wm.preferences button-layout "$LAYOUT"

# 2) GTK3 / GTK4 per-user settings files (some GTK3 apps read these instead of dconf)
for v in 3.0 4.0; do
  d="$HOME/.config/gtk-$v"; f="$d/settings.ini"
  mkdir -p "$d"
  [ -f "$f" ] && cp -n "$f" "$f.bak-wbtn"
  if [ ! -f "$f" ]; then
    printf '[Settings]\ngtk-decoration-layout=%s\n' "$LAYOUT" > "$f"
  elif grep -q '^gtk-decoration-layout' "$f"; then
    sed -i "s|^gtk-decoration-layout.*|gtk-decoration-layout=$LAYOUT|" "$f"
  elif grep -q '^\[Settings\]' "$f"; then
    sed -i "/^\[Settings\]/a gtk-decoration-layout=$LAYOUT" "$f"
  else
    printf '\n[Settings]\ngtk-decoration-layout=%s\n' "$LAYOUT" >> "$f"
  fi
done

# 3) Flatpak apps: let them read the same GTK settings
if command -v flatpak >/dev/null 2>&1; then
  flatpak override --user --filesystem=xdg-config/gtk-3.0:ro --filesystem=xdg-config/gtk-4.0:ro
fi

# 4) Qt apps on Wayland (e.g. LibreOffice with the Qt/KDE plugin) draw their own title bar:
#    use the GNOME-style decoration if it is installed.
mkdir -p "$HOME/.config/environment.d"
cat > "$HOME/.config/environment.d/90-window-buttons.conf" <<'ENV'
QT_WAYLAND_DECORATION=adwaita
ENV

echo "== after =="
gsettings get org.gnome.desktop.wm.preferences button-layout
echo
echo "Done. Close and reopen the app (or log out and in) to see the buttons."
echo "If LibreOffice still has no buttons, run:   SAL_USE_VCLPLUGIN=gtk3 libreoffice --writer"
echo "and, for Qt decorations:   sudo apt install qt6-wayland qt5-wayland"
