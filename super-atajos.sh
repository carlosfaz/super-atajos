#!/bin/bash
# super-atajos
# Instala los atajos tipo Windows en XFCE:
#   Super (sola)  -> buscador de aplicaciones/archivos (appfinder)
#   Super+Up      -> maximizar
#   Super+Down    -> si esta maximizada la restaura, si no la minimiza
# Ejecutar DENTRO de la sesion XFCE de la otra distro (no por ssh/tty).
set -e

# 1) Dependencias
if command -v apt >/dev/null;    then sudo apt install -y wmctrl xdotool x11-utils xfce4-appfinder xcape
elif command -v dnf >/dev/null;  then sudo dnf install -y wmctrl xdotool xorg-x11-utils xfce4-appfinder xcape
elif command -v pacman >/dev/null; then sudo pacman -S --needed --noconfirm wmctrl xdotool xorg-xprop xfce4-appfinder xcape
else echo "Instala a mano: wmctrl xdotool xprop xfce4-appfinder xcape"; fi

# 2) Script de Super+Down
mkdir -p "$HOME/bin"
cat > "$HOME/bin/super-down.sh" <<'EOF'
#!/bin/bash
WIN=$(xdotool getactivewindow) || exit 0
if xprop -id "$WIN" _NET_WM_STATE 2>/dev/null | grep -q '_NET_WM_STATE_MAXIMIZED'; then
    wmctrl -i -r "$WIN" -b remove,maximized_vert,maximized_horz
else
    xdotool windowminimize "$WIN"
fi
EOF
chmod +x "$HOME/bin/super-down.sh"

# 3) Atajos
CH=xfce4-keyboard-shortcuts
set_key() { xfconf-query -c $CH -p "/commands/custom/$1" -n -t string -s "$2" 2>/dev/null \
            || xfconf-query -c $CH -p "/commands/custom/$1" -s "$2"; }

# Super sola: xcape manda XF86Launch1 SOLO si sueltas Super sin otra tecla,
# asi Super+Flecha ya no abre el buscador.
xfconf-query -c $CH -p "/commands/custom/Super_L" -r 2>/dev/null || true
set_key "XF86Launch1"  "xfce4-appfinder --collapsed"
mkdir -p "$HOME/.config/autostart"
cat > "$HOME/.config/autostart/xcape-super.desktop" <<'EOF2'
[Desktop Entry]
Type=Application
Name=xcape Super
Exec=sh -c "pkill xcape; xcape -t 300 -e 'Super_L=XF86Launch1'"
EOF2
pkill xcape 2>/dev/null || true
xcape -t 300 -e 'Super_L=XF86Launch1'
set_key "<Super>Up"    "wmctrl -r :ACTIVE: -b add,maximized_vert,maximized_horz"
set_key "<Super>Down"  "$HOME/bin/super-down.sh"

echo "Listo. Si no responden, cierra sesion y vuelve a entrar."