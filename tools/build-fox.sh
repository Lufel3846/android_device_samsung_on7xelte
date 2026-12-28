#!/bin/bash
# OrangeFox 12.1 para o Galaxy J7 Prime (on7xelte). Não precisa de root.
# Esta árvore deve estar em <base fox_12.1>/device/samsung/on7xelte
#   PREPARE_ONLY=1  só baixa o kernel e prepara as fontes
#   DRASTIC=1       liga FOX_DRASTIC_SIZE_REDUCTION (se o ramdisk passar de 14 MiB)
set -eo pipefail

FOX_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)"
KERNEL="$FOX_DIR/kernel/samsung/exynos7870"
OUT="$FOX_DIR/out/target/product/on7xelte"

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
cd "$FOX_DIR"
export ALLOW_MISSING_DEPENDENCIES=true FOX_BUILD_DEVICE=on7xelte LC_ALL=C
set +e
source build/envsetup.sh
[ -z "$DRASTIC" ] || export FOX_DRASTIC_SIZE_REDUCTION=1
lunch twrp_on7xelte-eng || exit 1
rm -f "$OUT/recovery.img" "$OUT/ramdisk-recovery.img"
mka adbd recoveryimage 2>&1 | tee "$FOX_DIR/build-on7xelte.log"
rc=${PIPESTATUS[0]}
[ "$rc" -eq 0 ] || { echo "ERRO: build falhou, veja $FOX_DIR/build-on7xelte.log"; exit "$rc"; }

# 4. Pacote para o Odin
[ -s "$OUT/recovery.img" ] || { echo "ERRO: recovery.img não foi gerado."; exit 1; }
tar -H ustar -C "$OUT" -cf "$OUT/OrangeFox-on7xelte.tar" recovery.img || exit 1
ls -lh "$OUT/recovery.img" "$OUT/OrangeFox-on7xelte.tar"
