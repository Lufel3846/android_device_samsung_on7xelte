#!/bin/bash
# OrangeFox 12.1 para o Galaxy J7 Prime (on7xelte). Não precisa de root.
# Esta árvore deve estar em <base fox_12.1>/device/samsung/on7xelte
#   PREPARE_ONLY=1  só baixa o kernel e prepara as fontes
#   DRASTIC=1       liga FOX_DRASTIC_SIZE_REDUCTION (se o ramdisk passar de 14 MiB)
set -eo pipefail

FOX_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)"
KERNEL="$FOX_DIR/kernel/samsung/exynos7870"
REL_OUT="out/target/product/on7xelte"
IMG_DIR="$FOX_DIR/$REL_OUT"

[ -f "$FOX_DIR/build/envsetup.sh" ] && [ -d "$FOX_DIR/bootable/recovery" ] ||
    { echo "ERRO: $FOX_DIR não parece uma base do OrangeFox."; exit 1; }

# 1. Kernel de recovery
[ -d "$KERNEL" ] ||
    git clone --depth=1 -b twrp-12.1 \
        https://github.com/Exynos7870-Revived-Beta/android_kernel_samsung_exynos7870.git "$KERNEL"

# 2. Fontes: troca o conteúdo das extras pelo da Roboto-Regular. Os nomes
#    continuam existindo para o tema, e cópias iguais quase somem no LZMA.
THEME="$FOX_DIR/bootable/recovery/gui/theme"
BASE_FONT="$(find "$THEME" -type f -name 'Roboto-Regular.ttf' -print -quit)"
if [ -n "$BASE_FONT" ]; then
    find "$THEME" -type f \( -iname '*.ttf' -o -iname '*.otf' \) \
        ! -name 'Roboto-Regular.ttf' ! -name 'Roboto-Medium.ttf' \
        ! -name 'DroidSansMono.ttf' -print0 |
    while IFS= read -r -d '' f; do
        cmp -s "$BASE_FONT" "$f" || { cp "$BASE_FONT" "$f"; echo "fonte reduzida: ${f#"$THEME"/}"; }
    done
else
    echo "AVISO: Roboto-Regular.ttf não encontrada; fontes mantidas."
fi

[ -z "$PREPARE_ONLY" ] || { echo "== Preparação concluída"; exit 0; }

# 3. Build
# O tema do recovery é copiado para $OUT, mas o make instala em $OUT_DIR/target/...
# Se as duas variáveis não combinarem, o build falha no fim sem achar o twres.
cd "$FOX_DIR"
unset OUT OUT_DIR OUT_DIR_COMMON_BASE ANDROID_PRODUCT_OUT
export ALLOW_MISSING_DEPENDENCIES=true FOX_BUILD_DEVICE=on7xelte LC_ALL=C
set +e
source build/envsetup.sh
[ -z "$DRASTIC" ] || export FOX_DRASTIC_SIZE_REDUCTION=1
lunch twrp_on7xelte-eng || exit 1
[ -z "$OUT_DIR" ] || [ "$OUT_DIR" = out ] || echo "AVISO: a base definiu OUT_DIR=$OUT_DIR; usando out"
export OUT_DIR=out OUT="$IMG_DIR" ANDROID_PRODUCT_OUT="$IMG_DIR"

REAL_OUT="$(get_build_var PRODUCT_OUT)"
[ "$REAL_OUT" = "$REL_OUT" ] ||
    { echo "ERRO: PRODUCT_OUT é '$REAL_OUT', esperado '$REL_OUT'."; exit 1; }

rm -f "$IMG_DIR/recovery.img" "$IMG_DIR/ramdisk-recovery.img"
# O tema só é copiado na análise do Soong; força outra se ele não estiver lá
[ -f "$IMG_DIR/recovery/root/twres/ui.xml" ] || touch bootable/recovery/gui/Android.bp

# Chamada direta (é o que o mka faz), para nada trocar o OUT_DIR no caminho
build/soong/soong_ui.bash --make-mode adbd recoveryimage 2>&1 | tee "$FOX_DIR/build-on7xelte.log"
rc=${PIPESTATUS[0]}
[ "$rc" -eq 0 ] || { echo "ERRO: build falhou, veja $FOX_DIR/build-on7xelte.log"; exit "$rc"; }

# 4. Pacote para o Odin
[ -s "$IMG_DIR/recovery.img" ] || { echo "ERRO: recovery.img não foi gerado."; exit 1; }
tar -H ustar -C "$IMG_DIR" -cf "$IMG_DIR/OrangeFox-on7xelte.tar" recovery.img || exit 1
ls -lh "$IMG_DIR/recovery.img" "$IMG_DIR/OrangeFox-on7xelte.tar"
