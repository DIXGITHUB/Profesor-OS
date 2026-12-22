# Profesor OS 1.0

Sistema operativo ultra liviano basado en Debian 12 mínimo, diseñado para computadores con **2 GB de RAM** y procesadores Intel antiguos (64-bit, compatible con BIOS y UEFI).

![Escritorio de Profesor OS](screenshot-desktop.png)

## Qué incluye
- **Idioma:** Español México / Latinoamérica (`es_MX.UTF-8`), teclado `latam`.
- **Optimización para 2 GB de RAM:** ZRAM al 100%, auto-login directo sin gestor de pantalla pesado, escritorio Openbox + barra inferior `tint2` sin menús pesados.
- **Barra de tareas inferior:** Wi-Fi, Bluetooth, batería, volumen, botón de Modo Avión, botón de Brillo, hora y fecha en español, y botón Apagar/Reiniciar.
- **Programas preinstalados:**
  - Google Chrome (optimizado para poca RAM)
  - Celluloid (reproductor de video gratuito)
  - Viewnior (visor de fotos gratuito)
  - PCManFM (explorador de archivos y pendrives USB)
  - Instalador gráfico de Profesor OS (se elimina automáticamente tras instalar al disco)

## Cómo instalar Profesor OS
1. Descarga **`profesor-os-1.0-amd64.iso`** desde la sección **Releases** de este repositorio.
2. En otro computador, abre **[Rufus](https://rufus.ie)**, conecta un pendrive (mínimo 4 GB), selecciona `profesor-os-1.0-amd64.iso` y presiona **Empezar**.
3. Conecta el pendrive al computador donde lo instalarás, préndelo y entra al **Boot Menu** (`F12`, `F8`, `Esc` o `F2`) para arrancar desde el USB.
4. Selecciona **`Profesor OS (Iniciar / Instalar)`**.
5. Haz doble clic en el ícono **Instalar Profesor OS** en el escritorio, elige el disco interno, confirma y al terminar retira el pendrive y reinicia.

## Cómo actualizar sin perder nada
Para actualizar Google Chrome, el sistema y futuras mejoras de Profesor OS manteniendo intactas todas las carpetas y archivos personales:
```bash
profesor-update
```

## Compilar la ISO desde cero
```bash
sudo ./build.sh
```
