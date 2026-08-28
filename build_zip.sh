#!/usr/bin/env bash
set -e
PKGNAME="UltraIrisShaders-1.21-1.26.2.zip"
rm -f "$PKGNAME"
zip -r "$PKGNAME" shaders pack.png pack.mcmeta README.md
echo "Creado $PKGNAME"
