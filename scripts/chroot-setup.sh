#!/bin/bash
# Configuración interna de Profesor OS dentro del chroot Debian 12 (bookworm)
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
export LANG=C.UTF-8

echo "=== [1/8] Configurando repositorios Debian 12 + firmware Wi-Fi/BT ==="
cat > /etc/apt/sources.list <<EOF
deb http://deb.debian.org/debian bookworm main contrib non-free non-free-firmware
deb http://deb.debian.org/debian bookworm-updates main contrib non-free non-free-firmware
deb http://security.debian.org/debian-security bookworm-security main contrib non-free non-free-firmware
EOF

apt-get update -qq

echo "=== [2/8] Configurando idioma Español México / Latinoamérica ==="
apt-get install -y -qq --no-install-recommends locales tzdata keyboard-configuration console-setup
sed -i 's/^# *es_MX.UTF-8/es_MX.UTF-8/' /etc/locale.gen
locale-gen es_MX.UTF-8
update-locale LANG=es_MX.UTF-8 LC_ALL=es_MX.UTF-8 LANGUAGE=es_MX:es_419:es
ln -sf /usr/share/zoneinfo/America/Mexico_City /etc/localtime
dpkg-reconfigure -f noninteractive tzdata

echo "=== [3/8] Instalando kernel, live-boot, firmware Wi-Fi/Bluetooth y herramientas de disco ==="
apt-get install -y -qq --no-install-recommends \
    linux-image-amd64 \
    live-boot \
    systemd-sysv \
    dbus-x11 \
    sudo \
    ca-certificates \
    curl \
    wget \
    gnupg \
    zram-tools \
    rfkill \
    network-manager \
    network-manager-gnome \
    wpasupplicant \
    iw \
    bluez \
    blueman \
    firmware-linux-free \
    firmware-iwlwifi \
    firmware-realtek \
    firmware-atheros \
    firmware-brcm80211 \
    firmware-misc-nonfree \
    parted \
    dosfstools \
    e2fsprogs \
    squashfs-tools \
    efibootmgr \
    grub-pc-bin \
    grub-efi-amd64-bin \
    grub-common \
    grub2-common

echo "=== [4/8] Instalando X11 mínimo, Openbox, barra inferior tint2 y audio ==="
apt-get install -y -qq --no-install-recommends \
    xserver-xorg-core \
    xserver-xorg-input-libinput \
    xserver-xorg-video-intel \
    xserver-xorg-video-vesa \
    xserver-xorg-video-fbdev \
    xinit \
    x11-xserver-utils \
    openbox \
    tint2 \
    feh \
    dunst \
    libnotify-bin \
    cbatticon \
    brightnessctl \
    zenity \
    pipewire-audio \
    pipewire-alsa \
    pipewire-pulse \
    wireplumber \
    alsa-utils \
    volumeicon-alsa \
    papirus-icon-theme \
    fonts-dejavu-core \
    fonts-liberation \
    xdg-utils \
    xdg-user-dirs

echo "=== [5/8] Instalando SOLO las apps pedidas: Video, Fotos, Archivos mínimos y Google Chrome ==="
apt-get install -y -qq --no-install-recommends \
    celluloid \
    viewnior \
    pcmanfm \
    gvfs \
    gvfs-backends \
    udisks2

# Descargar e instalar Google Chrome estable (amd64)
curl -fsSL -o /tmp/google-chrome.deb https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
apt-get install -y -qq --no-install-recommends /tmp/google-chrome.deb
rm -f /tmp/google-chrome.deb

# Configurar tema de iconos Papirus y GTK limpio
mkdir -p /etc/gtk-3.0
cat > /etc/gtk-3.0/settings.ini <<EOF
[Settings]
gtk-icon-theme-name=Papirus-Dark
gtk-theme-name=Adwaita-dark
gtk-application-prefer-dark-theme=1
gtk-font-name=Sans 10
EOF

echo "=== [6/8] Optimizando RAM (ZRAM 100% + sysctl) y servicios ==="
cat > /etc/default/zramswap <<EOF
ALGO=lz4
PERCENT=100
PRIORITY=100
EOF

cat > /etc/sysctl.d/99-profesor-os.conf <<EOF
vm.swappiness=100
vm.vfs_cache_pressure=50
vm.dirty_background_ratio=5
vm.dirty_ratio=10
EOF

systemctl enable NetworkManager || true
systemctl enable bluetooth || true
systemctl enable zramswap || true

echo "=== [7/8] Identidad Profesor OS, usuario y auto-login ==="
echo "profesor-os" > /etc/hostname
cat > /etc/hosts <<EOF
127.0.0.1 localhost
127.0.1.1 profesor-os
EOF

cat > /etc/os-release <<EOF
PRETTY_NAME="Profesor OS 1.3"
NAME="Profesor OS"
VERSION_ID="1.3"
VERSION="1.3 (Ligero)"
ID=profesor-os
ID_LIKE=debian
HOME_URL="https://github.com/DIXGITHUB"
EOF

# Permisos de scripts propios
chmod +x /usr/local/bin/profesor-*
chmod +x /etc/skel/.xinitrc

# Crear usuario 'profesor' con auto-login
if ! id -u profesor >/dev/null 2>&1; then
    useradd -m -s /bin/bash -G sudo,audio,video,netdev,bluetooth,plugdev profesor
    echo "profesor:profesor" | chpasswd
fi
echo "root:profesor" | chpasswd
echo "profesor ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/profesor
chmod 440 /etc/sudoers.d/profesor

# Copiar configuración de /etc/skel al home de profesor y crear carpetas en español
cp -a /etc/skel/. /home/profesor/
mkdir -p /home/profesor/{Escritorio,Descargas,Documentos,Imágenes,Videos}
chmod +x /home/profesor/Escritorio/*.desktop 2>/dev/null || true
chmod +x /etc/skel/Escritorio/*.desktop 2>/dev/null || true
chown -R profesor:profesor /home/profesor

# Auto-login en tty1 sin Display Manager pesado
mkdir -p /etc/systemd/system/getty@tty1.service.d
cat > /etc/systemd/system/getty@tty1.service.d/autologin.conf <<EOF
[Service]
ExecStart=
ExecStart=-/sbin/agetty --autologin profesor --noclear %I \$TERM
EOF

# Asociaciones por defecto (Chrome, Celluloid, Viewnior)
mkdir -p /home/profesor/.config
cat > /home/profesor/.config/mimeapps.list <<EOF
[Default Applications]
text/html=profesor-chrome.desktop
x-scheme-handler/http=profesor-chrome.desktop
x-scheme-handler/https=profesor-chrome.desktop
video/mp4=io.github.celluloid_player.Celluloid.desktop
video/x-matroska=io.github.celluloid_player.Celluloid.desktop
video/x-msvideo=io.github.celluloid_player.Celluloid.desktop
video/webm=io.github.celluloid_player.Celluloid.desktop
image/jpeg=viewnior.desktop
image/png=viewnior.desktop
image/gif=viewnior.desktop
image/webp=viewnior.desktop
inode/directory=pcmanfm.desktop
EOF
chown profesor:profesor /home/profesor/.config/mimeapps.list

# Configurar GRUB por defecto para instalaciones en disco
mkdir -p /etc/default
cat > /etc/default/grub <<EOF
GRUB_DEFAULT=0
GRUB_TIMEOUT=2
GRUB_DISTRIBUTOR="Profesor OS"
GRUB_CMDLINE_LINUX_DEFAULT="quiet"
GRUB_CMDLINE_LINUX=""
EOF

echo "=== [8/8] Limpiando cachés y archivos innecesarios para mínimo tamaño ==="
apt-get autoremove -y -qq
apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* /usr/share/doc/* /usr/share/man/* /usr/share/info/*

echo "=== Chroot Profesor OS completado ==="
