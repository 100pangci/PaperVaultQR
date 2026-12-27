# PaperVaultQR

<a name="project-top"></a>

<p align="center"><img src=".github/readme-banner.svg" width="100%" alt="Desktop / QR codes — Back up to paper"></p>

<p align="center"><a href="README.md">English</a> · <a href="README.zh.md">简体中文</a> · <a href="README.jp.md">日本語</a> · <a href="README.ru.md">Русский</a> · <a href="README.ko-kp.md">한국어</a> · <strong>Español</strong></p>

<p align="center"><a href="#guide-1">Capturas de pantalla</a> &nbsp; · &nbsp; <a href="#guide-6">Inicio rápido</a> &nbsp; · &nbsp; <a href="#guide-3">Características</a></p>

[![CI](https://github.com/100pangci/PaperVaultQR/actions/workflows/ci.yml/badge.svg)](https://github.com/100pangci/PaperVaultQR/actions/workflows/ci.yml)
[![License: MPL-2.0](https://img.shields.io/badge/License-MPL_2.0-blue.svg)](LICENSE)
![Platform: Windows | Linux](https://img.shields.io/badge/Platform-Windows%20|%20Linux-lightgrey)

PaperVaultQR divide archivos de texto en múltiples códigos QR, genera un documento de Word imprimible y restaura el contenido original a partir de una carpeta de imágenes de códigos QR escaneados. Está diseñado para **respaldos en papel fuera de línea de datos cifrados de alta entropía**, como exportaciones de bóvedas de Bitwarden, semillas de billeteras cifradas o texto cifrado GPG/PGP.

---

<a name="guide-1"></a>

## Capturas de pantalla

![English UI](Picture/PaperVaultQR_en_us.png)

## Logo

| Fondo claro | Fondo oscuro |
|---|---|
| ![Light](Picture/LOGO_dark_white.png) | ![Dark](Picture/LOGO_white_dark.png) |

---

<a name="guide-3"></a>

## Características

- Divide archivos de entrada en fragmentos de QR de `500` caracteres
- Convierte automáticamente las entradas que no sean UTF-8 a `base64` antes de la codificación y las restaura durante la recuperación
- Genera un documento de Word imprimible (A4, márgenes de `1.0 cm`, diseño de QR multi-columna)
- Preserva el nombre de archivo original en la secuencia de QR para una recuperación precisa
- Decodifica imágenes `png`, `jpg`, `jpeg` de una carpeta escaneada en orden de nombre de archivo y restaura los datos de texto o binarios
- Corrección de errores Reed-Solomon entre bloques: añade bloques de QR redundantes (0–100%) para recuperar datos de escaneos faltantes o dañados
- GUI de escritorio (customtkinter) y CLI, con `auto` más 20 idiomas integrados

## Notas

- Las entradas en UTF-8 utilizan segmentación de texto directa y codificación QR.
- Los archivos que no son UTF-8 se convierten primero a `base64` y luego se segmentan siguiendo el mismo flujo.
- Los códigos QR utilizan el nivel de corrección de errores `M` para mejorar el reconocimiento ante daños leves, manchas o pliegues.
- Los archivos de salida de codificación utilizan sufijos localizados como `_ColdStorage`, `_冷存储`, `_コールドストレージ`.
- Los archivos recuperados se guardan en el directorio padre de la carpeta de escaneo; si se detecta el nombre de archivo original, se preserva con un sufijo de recuperación.
- Esta herramienta está destinada únicamente a contenido **ya cifrado**.

---

## Requisitos

- Python 3.10+

```bash
pip install segno python-docx pillow pyzbar customtkinter numpy reedsolo
```

> **Nota:** al ejecutar desde el código fuente, `pyzbar` requiere la biblioteca del sistema `zbar` en Linux: `sudo apt-get install libzbar0` (Debian/Ubuntu) o `sudo dnf install zbar` (Fedora/RHEL). El ejecutable GUI empaquetado ya incluye zbar, por lo que los usuarios finales no necesitan instalarlo.

---

<a name="guide-6"></a>

## Inicio rápido

### Generar páginas de QR imprimibles

```bash
python src/core/auto_split_qr.py ruta/al/input.txt
```

Se pueden pasar varios archivos a la vez. El resultado se guarda junto al archivo de entrada con un sufijo localizado.

### Restaurar contenido escaneado

```bash
python src/core/scanner_decoder.py ruta/a/carpeta_de_imagenes_escaneadas
```

Por defecto usa `./scanned_pages` si no se proporciona una ruta. Lee archivos `png`, `jpg`, `jpeg`.

### Iniciar la GUI de escritorio

```bash
python src/gui.py
```

---

## Uso de la CLI

### Selección de idioma

```bash
python src/core/auto_split_qr.py --lang zh_cn ruta/al/input.txt
python src/core/auto_split_qr.py --lang en_us ruta/al/input.txt
python src/core/auto_split_qr.py --lang auto ruta/al/input.txt
```

Para elegir el idioma de recuperación, pase la carpeta de escaneos a `auto_split_qr.py`. El script `scanner_decoder.py` interpreta el primer argumento como una carpeta y detecta el idioma automáticamente.

```bash
python src/core/auto_split_qr.py --lang es_es ruta/a/carpeta_de_imagenes_escaneadas
python src/core/auto_split_qr.py --lang auto ruta/a/carpeta_de_imagenes_escaneadas
```

### Locales soportados

`auto`, `bo`, `da_dk`, `de_de`, `en_us`, `es_es`, `fr`, `he_il`, `hi_in`, `it_it`, `ja_jp`, `ko_kp`, `ko_kr`, `pt_br`, `ru_ru`, `th_th`, `tr`, `ug_cn`, `uk_ua`, `vi_vn`, `zh_cn`

---

## Características de la GUI

Configure la redundancia entre bloques en la interfaz gráfica antes de codificar. La interfaz guarda los ajustes en `~/.papervaultqr/config.json`. La CLI usa los valores predeterminados, sin redundancia. El límite es de 255 bloques en total y se necesitan al menos dos bloques de paridad. Si hay más de 253 bloques de datos, el programa avisa y continúa sin redundancia. Revise el registro antes de imprimir.

- Selección de uno o más archivos para codificar
- Selección de una carpeta para decodificar
- Idioma: `auto` o cualquier local integrado
- **Ajustes de diseño de QR** ajustables antes de la codificación:

| Ajuste | Descripción |
|---|---|
| Tamaño del fragmento | Caracteres por código QR |
| Error de QR | Nivel de corrección de errores: `L` / `M` / `Q` / `H` |
| Corrección de errores entre bloques | Redundancia RS 0–100% (0 = desactivado) |
| Ancho de QR (cm) | Ancho de cada código QR en la página |
| Tamaño de fuente de etiqueta | Tamaño de fuente para las etiquetas de QR |
| Columnas / Página | Número de columnas en la tabla de Word |
| Margen de página (cm) | Margen del documento |

Haga clic en **Restore Defaults** para restablecer todos los ajustes a los valores integrados.

---

## Parámetros por defecto

| Parámetro | Valor |
|---|---|
| Caracteres por fragmento | 500 |
| Corrección de errores de QR | `M` |
| Corrección RS entre bloques | 0 (desactivado) |
| Margen de página | 1.0 cm |
| Tamaño de página | A4 |
| Columnas de diseño | 4 |

---

## Recomendaciones de escaneo

- Use **300 DPI** o **600 DPI** al escanear
- Prefiera el modo escala de grises o blanco y negro
- Mantenga los códigos QR completos; evite cortar los bordes
- Si un solo QR falla al decodificar, recorte esa imagen e inténtelo de nuevo

---

## Resultados de prueba

- Verificado con una carga de **313 KB** $\rightarrow$ **642** códigos QR
- Después de imprimir y escanear en orden, solo **2** códigos QR fallaron al decodificar; recortar y reintentar esos 2 tuvo éxito

---

## Consejos de seguridad

- Las impresiones a chorro de tinta **no son resistentes al agua**; utilice fundas selladas o plastificado para el almacenamiento a largo plazo
- Los respaldos en papel deben contener **únicamente datos cifrados**; el contenido no cifrado aún puede ser leído
- Mantenga seguro el secreto de descifrado original; la recuperación es imposible sin él, incluso si las páginas de QR permanecen intactas

---

## Estructura del proyecto

```
PaperVaultQR/
├── src/
│   ├── core/
│   │   ├── auto_split_qr.py    # Codifica la entrada en códigos QR y genera doc de Word
│   │   └── scanner_decoder.py  # Decodifica imágenes escaneadas y restaura el contenido original
│   ├── i18n/
│   │   ├── core_texts.py       # Cadenas i18n de la CLI
│   │   ├── ui_texts.py         # Cadenas i18n de la GUI
│   │   └── locales/            # Archivos de traducción JSON (20 locales)
│   ├── config.py               # ~/.papervaultqr/config.json
│   ├── gui.py                  # GUI de escritorio (customtkinter)
│   ├── app_version.py          # Ayudante de versión
│   └── icon/                   # Iconos de la aplicación
├── Picture/                    # Capturas de pantalla y activos del logo
├── scripts/                    # Scripts de ayuda para el desarrollo
├── build_gui_exe.bat           # Script de compilación de PyInstaller para Windows
├── build_gui_linux.sh          # Script de compilación de PyInstaller para Linux
└── .github/workflows/
    ├── ci.yml                  # Verificación de lint e importaciones
    └── release.yml             # Compilación y lanzamiento en etiqueta v*
```

---

## Compilación

### Windows

```bat
python -m pip install numpy reedsolo
build_gui_exe.bat
```

### Linux

```bash
chmod +x build_gui_linux.sh
./build_gui_linux.sh
```

### GitHub Actions

Al publicar una etiqueta `v*` se activa **release.yml**, que compila los ejecutables de Windows y Linux y crea un GitHub Release con los artefactos.

---

## Desarrollo

```bash
git clone https://github.com/100pangci/PaperVaultQR.git
cd PaperVaultQR
python -m venv .venv
# .venv\Scripts\activate  (Windows)
# source .venv/bin/activate (Linux)
pip install segno python-docx pillow pyzbar customtkinter numpy reedsolo
```

### Estilo de código

PEP 8 con un límite de línea de 120 caracteres, aplicado por [Flake8](.flake8). Ejecute la verificación:

```bash
python -m pip install flake8
python -m flake8 src/ --max-line-length=120
```

---

## Licencia

[Mozilla Public License 2.0](LICENSE)

---

## Agradecimientos

- [segno](https://github.com/heuer/segno) — Generación de códigos QR
- [python-docx](https://github.com/python-openxml/python-docx) — Creación de documentos de Word
- [customtkinter](https://github.com/TomSchimansky/CustomTkinter) — Toolkit de GUI moderno
- [pyzbar](https://github.com/NaturalHistoryMuseum/pyzbar) — Decodificación de QR/códigos de barras
- [reedsolo](https://pypi.org/project/reedsolo/) — Corrección de errores Reed-Solomon
- [Pillow](https://pypi.org/project/pillow/) — Procesamiento de imágenes
- [NumPy](https://numpy.org/) — Operaciones numéricas

---

<p align="center"><a href="https://github.com/100pangci">100pangci</a> &nbsp; · &nbsp; <a href="#project-top">↑ PaperVaultQR</a></p>
