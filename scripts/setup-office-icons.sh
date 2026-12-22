#!/bin/bash
set -e

FLATPAK_APPS="$HOME/.local/share/flatpak/exports/share/applications"
FLATPAK_ICONS="$HOME/.local/share/flatpak/exports/share/icons"
DESKTOP_DIR="$HOME/Escritorio"
LOCAL_APPS="$HOME/.local/share/applications"

mkdir -p "$LOCAL_APPS" "$HOME/.config" "$HOME/.local/share/icons" "$DESKTOP_DIR"

# 1. Copiar archivos .desktop reales a ~/.local/share/applications y al Escritorio
for app in deckcraft wordcraft pdfcraft; do
    SRC="$FLATPAK_APPS/ai.storyteller.${app}.desktop"
    if [ -e "$SRC" ]; then
        cp -L "$SRC" "$LOCAL_APPS/ai.storyteller.${app}.desktop"
        cp -L "$SRC" "$DESKTOP_DIR/ai.storyteller.${app}.desktop"
        chmod +x "$DESKTOP_DIR/ai.storyteller.${app}.desktop"
    else
        echo "Aviso: no se encontró $SRC"
    fi
done

# 2. Renombrar los 3 íconos del escritorio a PowerPoint, Word y PDF (sin depender de python3)
rename_desktop() {
    local file="$1"
    local newname="$2"
    [ -f "$file" ] || return 0
    awk -v newname="$newname" '
        /^\[/ { in_entry = ($0 == "[Desktop Entry]") }
        in_entry && /^Name(\[.*\])?=/ {
            if (!done) { print "Name=" newname; done = 1 }
            next
        }
        { print }
        END { if (!done) print "Name=" newname }
    ' "$file" > "${file}.tmp" && mv "${file}.tmp" "$file"
    chmod +x "$file"
}

rename_desktop "$DESKTOP_DIR/ai.storyteller.deckcraft.desktop" "PowerPoint"
rename_desktop "$DESKTOP_DIR/ai.storyteller.wordcraft.desktop" "Word"
rename_desktop "$DESKTOP_DIR/ai.storyteller.pdfcraft.desktop" "PDF"

# Renombrar también los archivos .desktop físicos para mayor claridad
mv -f "$DESKTOP_DIR/ai.storyteller.deckcraft.desktop" "$DESKTOP_DIR/PowerPoint.desktop" 2>/dev/null || true
mv -f "$DESKTOP_DIR/ai.storyteller.wordcraft.desktop" "$DESKTOP_DIR/Word.desktop" 2>/dev/null || true
mv -f "$DESKTOP_DIR/ai.storyteller.pdfcraft.desktop" "$DESKTOP_DIR/PDF.desktop" 2>/dev/null || true

# 3. Copiar los logos reales (siguiendo symlinks de Flatpak)
if [ -d "$FLATPAK_ICONS" ]; then
    rm -rf "$HOME/.local/share/icons/hicolor"
    cp -rL "$FLATPAK_ICONS/"* "$HOME/.local/share/icons/" 2>/dev/null || true
    cp -rL /var/lib/flatpak/exports/share/icons/* "$HOME/.local/share/icons/" 2>/dev/null || true
    rm -f "$HOME/.local/share/icons/hicolor/icon-theme.cache"
fi

# 4. Asociar .pptx/.ppt -> DeckCraft, .docx/.doc -> WordCraft, .pdf -> PdfCraft
cat > "$HOME/.config/mimeapps.list" <<'EOF'
[Default Applications]
application/vnd.openxmlformats-officedocument.presentationml.presentation=ai.storyteller.deckcraft.desktop
application/vnd.ms-powerpoint=ai.storyteller.deckcraft.desktop
application/vnd.openxmlformats-officedocument.wordprocessingml.document=ai.storyteller.wordcraft.desktop
application/msword=ai.storyteller.wordcraft.desktop
application/pdf=ai.storyteller.pdfcraft.desktop
EOF
cp "$HOME/.config/mimeapps.list" "$LOCAL_APPS/mimeapps.list"
update-desktop-database "$LOCAL_APPS" 2>/dev/null || true

# 5. Refrescar el escritorio
pkill pcmanfm 2>/dev/null || true
sleep 1
setsid pcmanfm --desktop >/dev/null 2>&1 < /dev/null &

echo "=============================================="
echo " ¡LISTO! PowerPoint, Word y PDF configurados."
echo " (.pptx -> PowerPoint, .docx -> Word, .pdf -> PDF)"
echo "=============================================="
