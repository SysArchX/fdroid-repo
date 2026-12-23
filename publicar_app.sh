#!/usr/bin/env bash
# publicar_app.sh — publica um APK novo no repo F-Droid da SysArchX iOS Suite
#
# Uso:
#   ./publicar_app.sh /caminho/para/app-debug.apk
#   ./publicar_app.sh /caminho/para/app-debug.apk "Ajustes"
#
# O que o script faz:
#   1. Le o nome do pacote e o versionCode do APK.
#   2. Copia o APK para fdroid/repo/<pacote>_<versionCode>.apk.
#   3. Roda fdroid update --create-metadata --use-date-from-apk.
#   4. Faz git add, commit e push para o GitHub Pages.
#   5. Imprime a URL do repositorio e o fingerprint SHA-256.

set -euo pipefail

# ---------- caminhos fixos ----------
SUITE_DIR="/home/lazaro/fdroid-suite"
FDROID_DIR="$SUITE_DIR/fdroid"
REPO_DIR="$FDROID_DIR/repo"
export JAVA_HOME="${JAVA_HOME:-/usr/lib/jvm/java-21-openjdk-arm64}"
export PATH="$JAVA_HOME/bin:$PATH"
export ANDROID_HOME="${ANDROID_HOME:-/home/lazaro/android-sdk}"

REPO_URL="https://sysarchx.github.io/fdroid-repo/fdroid/repo"
PAGES_URL="https://sysarchx.github.io/fdroid-repo/"
FINGERPRINT="69:60:98:01:E7:2A:A3:07:FA:E3:24:A3:60:C5:98:E7:54:F4:88:59:7E:5F:8B:FF:EF:74:9A:B2:F7:C6:AA:C1"

# ---------- funcoes ----------
erro() { echo "ERRO: $*" >&2; exit 1; }

achar_aapt() {
    local aapt
    aapt=$(ls -1 "$ANDROID_HOME"/build-tools/*/aapt 2>/dev/null | sort -V | tail -1 || true)
    [ -n "$aapt" ] && [ -x "$aapt" ] || erro "aapt nao encontrado em $ANDROID_HOME/build-tools"
    echo "$aapt"
}

# ---------- argumentos ----------
APK_IN="${1:-}"
NOME_APP="${2:-}"

if [ -z "$APK_IN" ]; then
    echo "Uso: $0 <caminho-do-apk> [nome-do-app]"
    exit 1
fi
[ -f "$APK_IN" ] || erro "arquivo nao existe: $APK_IN"
APK_IN=$(readlink -f "$APK_IN")

# ---------- leitura do APK ----------
AAPT=$(achar_aapt)
BADGING=$("$AAPT" dump badging "$APK_IN" 2>/dev/null) || erro "aapt nao conseguiu ler o APK"
PKG=$(echo "$BADGING" | grep -oP "^package: name='\K[^']+" | head -1)
VCODE=$(echo "$BADGING" | grep -oP "^package:.*versionCode='\K[0-9]+" | head -1)
VNAME=$(echo "$BADGING" | grep -oP "^package:.*versionName='\K[^']+" | head -1)
[ -n "$PKG" ] || erro "nao achei o nome do pacote no APK"
[ -n "$VCODE" ] || erro "nao achei o versionCode no APK"
VNAME="${VNAME:-$VCODE}"
NOME_APP="${NOME_APP:-$(basename "$APK_IN" .apk)}"

echo "== App: $NOME_APP ($PKG) versao $VNAME (codigo $VCODE)"

# ---------- copia do APK ----------
DEST="$REPO_DIR/${PKG}_${VCODE}.apk"
mkdir -p "$REPO_DIR"

if [ -f "$DEST" ] && cmp -s "$APK_IN" "$DEST"; then
    echo "== APK igual ao que ja esta no repo, sem copia"
else
    cp -f "$APK_IN" "$DEST"
    echo "== APK copiado para $DEST"
fi
chmod 644 "$DEST"

# ---------- metadados ----------
META="$FDROID_DIR/metadata/$PKG.yml"
if [ ! -f "$META" ]; then
    echo "== Metadados novos: $META"
    cat > "$META" <<EOF
Categories:
  - System
License: Unknown
AuthorName: SysArchX
WebSite: $PAGES_URL
SourceCode: https://github.com/SysArchX
IssueTracker: https://github.com/SysArchX/fdroid-repo/issues
Summary: $NOME_APP da SysArchX iOS Suite com visual iOS 27 e Liquid Glass real
Description: |-
  $NOME_APP faz parte da SysArchX iOS Suite.

  Reconstroi a experiencia do iOS 27 no Android com Liquid Glass real:
  vidro translucido, blur, bordas com brilho e animacoes nativas.

  Ajuste o resumo e a descricao em fdroid/metadata/$PKG.yml se precisar.
EOF
else
    echo "== Metadados ja existem: $META"
fi

# Icone do app na lista de metadados (opcional, mas deixa a loja bonita).
ICON_META="$FDROID_DIR/metadata/$PKG/pt-BR/icon.png"
if [ ! -f "$ICON_META" ]; then
    if [ -f "$FDROID_DIR/icon.png" ]; then
        mkdir -p "$(dirname "$ICON_META")"
        cp "$FDROID_DIR/icon.png" "$ICON_META"
        mkdir -p "$FDROID_DIR/metadata/$PKG"
        cp "$FDROID_DIR/icon.png" "$FDROID_DIR/metadata/$PKG/icon.png"
        echo "== Icone padrao aplicado (troque por $ICON_META)"
    fi
fi

# ---------- indices assinados ----------
cd "$FDROID_DIR"
echo "== fdroid update"
fdroid update --create-metadata --use-date-from-apk
echo "== Indices assinados gerados"

# ---------- git ----------
cd "$SUITE_DIR"
git add -A
if git diff --cached --quiet; then
    echo "== Nada novo no git"
else
    git commit -q -m "Publica $NOME_APP $VNAME ($PKG) no repo F-Droid"
    echo "== Commit criado"
    git push -q origin main
    echo "== Push feito"
fi

# ---------- resultado ----------
cat <<EOF

================================================================
URL DO REPOSITORIO (cole no F-Droid):
  $REPO_URL

FINGERPRINT SHA-256:
  $FINGERPRINT

Pagina do repo:
  $PAGES_URL

App publicado: $NOME_APP ($PKG) versao $VNAME
================================================================
EOF
