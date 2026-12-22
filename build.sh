#!/bin/bash
# Script principal para construir Profesor OS (ISO híbrida BIOS + UEFI)
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
WORK_DIR="${PROJECT_DIR}/work"
CHROOT_DIR="${WORK_DIR}/chroot"
ISO_DIR="${WORK_DIR}/iso"
OUT_ISO="${PROJECT_DIR}/profesor-os-1.0-amd64.iso"

if [ "$(id -u)" -ne 0 ]; then
    echo "Ejecuta este script con sudo: sudo ./build.sh"
    exit 1
fi

cleanup_mounts() {
    umount -lf "${CHROOT_DIR}/dev/pts" 2>/dev/null || true
    umount -lf "${CHROOT_DIR}/dev" 2>/dev/null || true
    umount -lf "${CHROOT_DIR}/proc" 2>/dev/null || true
    umount -lf "${CHROOT_DIR}/sys" 2>/dev/null || true
}
trap cleanup_mounts EXIT

echo ">>> [1/6] Limpiando directorio de trabajo..."
cleanup_mounts
rm -rf "${WORK_DIR}"
mkdir -p "${CHROOT_DIR}" "${ISO_DIR}/live" "${ISO_DIR}/boot/grub"

echo ">>> [2/6] Generando fondo de pantalla de Profesor OS..."
python3 "${PROJECT_DIR}/scripts/make-wallpaper.py" \
    "${PROJECT_DIR}/overlay/usr/share/profesor-os/wallpaper.png"

echo ">>> [3/6] Descargando base mínima de Debian 12 (bookworm)..."
KEYRING="/usr/share/keyrings/debian-bookworm-release.gpg"
if [ ! -f "$KEYRING" ]; then
    curl -fsSL https://ftp-master.debian.org/keys/release-12.asc | gpg --dearmor > "$KEYRING"
    curl -fsSL https://ftp-master.debian.org/keys/archive-key-12.asc | gpg --dearmor >> "$KEYRING"
fi
debootstrap --arch=amd64 --variant=minbase --keyring="$KEYRING" \
    bookworm "${CHROOT_DIR}" http://deb.debian.org/debian

echo ">>> [4/6] Aplicando archivos y scripts de Profesor OS..."
cp -a "${PROJECT_DIR}/overlay/." "${CHROOT_DIR}/"
cp "${PROJECT_DIR}/scripts/chroot-setup.sh" "${CHROOT_DIR}/tmp/chroot-setup.sh"
chmod +x "${CHROOT_DIR}/tmp/chroot-setup.sh"

# Montar sistemas virtuales y ejecutar configuración dentro del chroot
mount --bind /dev "${CHROOT_DIR}/dev"
mount --bind /dev/pts "${CHROOT_DIR}/dev/pts"
mount -t proc proc "${CHROOT_DIR}/proc"
mount -t sysfs sysfs "${CHROOT_DIR}/sys"
cp /etc/resolv.conf "${CHROOT_DIR}/etc/resolv.conf"

chroot "${CHROOT_DIR}" /tmp/chroot-setup.sh
rm -f "${CHROOT_DIR}/tmp/chroot-setup.sh"

cleanup_mounts

echo ">>> [5/6] Comprimiendo sistema de archivos (squashfs)..."
cp "${CHROOT_DIR}"/boot/vmlinuz-* "${ISO_DIR}/live/vmlinuz"
cp "${CHROOT_DIR}"/boot/initrd.img-* "${ISO_DIR}/live/initrd"

mksquashfs "${CHROOT_DIR}" "${ISO_DIR}/live/filesystem.squashfs" \
    -comp zstd -Xcompression-level 15 -b 1M -noappend

echo ">>> [6/6] Generando ISO híbrida BIOS + UEFI (${OUT_ISO})..."
cat > "${ISO_DIR}/boot/grub/grub.cfg" <<EOF
set default=0
set timeout=5

menuentry "Profesor OS 1.0 (Iniciar / Instalar)" {
    linux /live/vmlinuz boot=live quiet locales=es_MX.UTF-8 keyboard-layouts=latam
    initrd /live/initrd
}

menuentry "Profesor OS 1.0 (Modo seguro gráficos)" {
    linux /live/vmlinuz boot=live nomodeset locales=es_MX.UTF-8 keyboard-layouts=latam
    initrd /live/initrd
}
EOF

grub-mkrescue -o "${OUT_ISO}" "${ISO_DIR}" -- -volid "PROFESOR_OS"

chown "${SUDO_USER:-ubuntu}:${SUDO_USER:-ubuntu}" "${OUT_ISO}" 2>/dev/null || true
ls -lh "${OUT_ISO}"
echo ">>> ¡LISTO! ISO generada en: ${OUT_ISO}"
