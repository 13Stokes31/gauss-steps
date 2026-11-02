#!/bin/sh
# Instala este paquete para usarlo en local: #import "@local/<nombre>:<versión>": …
# Destino: $XDG_DATA_HOME/typst/packages/local (por defecto ~/.local/share/…),
# la carpeta de paquetes locales de Typst en Linux.
set -e
cd "$(dirname "$0")"
name=$(sed -n 's/^name = "\(.*\)"/\1/p' typst.toml)
version=$(sed -n 's/^version = "\(.*\)"/\1/p' typst.toml)
dest="${XDG_DATA_HOME:-$HOME/.local/share}/typst/packages/local/$name/$version"
mkdir -p "$dest"
cp lib.typ typst.toml README.md LICENSE "$dest"/
echo "Instalado en $dest"
echo "Úsalo con: #import \"@local/$name:$version\": *"
