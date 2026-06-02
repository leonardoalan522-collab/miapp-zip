#!/usr/bin/env bash
set -e

# VARIABLES — edítalas si quieres
APP_SLUG="miapp"
APP_NAME="MiApp"
BUNDLE_ID="com.tuempresa.miapp"
VERSION="0.1.0"
AUTHOR="Tu Nombre"
AUTHOR_EMAIL="tu@correo.com"
ZIP_NAME="miapp.zip"

# Directorio de trabajo
TMPDIR="./${APP_SLUG}_tmp"
rm -rf "$TMPDIR"
mkdir -p "$TMPDIR/src/${APP_SLUG}"

# pyproject.toml
cat > "$TMPDIR/pyproject.toml" <<EOF
[build-system]
requires = ["setuptools", "wheel"]
build-backend = "setuptools.build_meta"

[tool.briefcase]
project_name = "$APP_NAME"
application_name = "$APP_NAME"
bundle = "$BUNDLE_ID"
version = "$VERSION"
description = "Ejemplo minimal Toga app"
author = "$AUTHOR"
author_email = "$AUTHOR_EMAIL"
license = "MIT"
url = "https://example.com"

[tool.briefcase.app.${APP_SLUG}]
formal_name = "$APP_NAME"
app_name = "$APP_SLUG"
bundle = "$BUNDLE_ID"
version = "$VERSION"
description = "Ejemplo minimal Toga app"
sources = ["src/${APP_SLUG}"]
requires = ["toga"]
EOF

# src/__init__.py
cat > "$TMPDIR/src/${APP_SLUG}/__init__.py" <<'PY'
# package marker
from .app import main
PY

# src/app.py
cat > "$TMPDIR/src/${APP_SLUG}/app.py" <<'PY'
import toga
from toga.style import Pack
from toga.style.pack import COLUMN, CENTER

class MiApp(toga.App):

    def startup(self):
        main_box = toga.Box(style=Pack(direction=COLUMN, alignment=CENTER, padding=20))

        lbl = toga.Label("Hola desde Toga + Briefcase", style=Pack(padding=(0, 0, 10)))
        btn = toga.Button("Presióname", on_press=self.on_press, style=Pack(width=200))

        main_box.add(lbl)
        main_box.add(btn)

        self.main_window = toga.MainWindow(title=self.formal_name)
        self.main_window.content = main_box
        self.main_window.show()

    def on_press(self, widget):
        self.main_window.info_dialog("¡Hola!", "Has presionado el botón")

def main():
    return MiApp()
    
if __name__ == '__main__':
    app = main()
    app.main_loop()
PY

# README
cat > "$TMPDIR/README.md" <<EOF
MiApp - ejemplo mínimo Toga + Briefcase

Instrucciones:
1) Crear entorno:
   python3 -m venv .venv
   source .venv/bin/activate
   pip install --upgrade pip setuptools wheel
   pip install briefcase toga

2) Probar en macOS:
   briefcase dev

3) Crear/build iOS:
   briefcase create iOS
   briefcase build iOS
   briefcase run iOS --simulate

4) Abrir en Xcode para firmar:
   open iOS/${APP_SLUG}.xcodeproj
EOF

# LICENSE (MIT simple)
cat > "$TMPDIR/LICENSE" <<'LIC'
MIT License
Copyright (c) $(date +%Y) $AUTHOR
Permission is hereby granted, free of charge...
LIC

# empaqueta
cd "$TMPDIR"
zip -r "../$ZIP_NAME" ./*
cd ..
rm -rf "$TMPDIR"

echo "Listo: se creó $ZIP_NAME en $(pwd). Descomprime y sigue las instrucciones en README.md"