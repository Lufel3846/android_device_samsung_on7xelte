# OrangeFox Recovery para o Samsung Galaxy J7 Prime (on7xelte)

Device tree do OrangeFox `fox_12.1` para o J7 Prime (SM-G610x), com o layout de
partições original, sem partição `VENDOR`.

> Status: ainda não compilada nem testada em aparelho.

## Compilar

Com a base `fox_12.1` do OrangeFox já sincronizada, na raiz dela:

```bash
git clone -b fox_12.1 https://github.com/Lufel3846/android_device_samsung_on7xelte.git device/samsung/on7xelte
./device/samsung/on7xelte/tools/build-fox.sh
```

O script baixa o kernel, reduz as fontes do tema, compila e gera
`out/target/product/on7xelte/OrangeFox-on7xelte.tar` para o Odin.
Se o ramdisk passar do limite de 14 MiB do sboot, use `DRASTIC=1` antes do comando.

## Diferenças em relação à árvore original

- `/data` declara o footer de FDE usado pela ROM LineageOS 18.1, além do FBE
- Sem entradas de `VENDOR`, que nesta ROM fica dentro de `SYSTEM`
- Sem o binário `zip`, para economizar espaço no ramdisk

## Créditos

- Árvore original: [Exynos7870-Revived-Beta](https://github.com/Exynos7870-Revived-Beta/android_device_samsung_on7xelte) (batuhantrkgl e Brian Nahuel Gotte)
- Kernel: [android_kernel_samsung_exynos7870](https://github.com/Exynos7870-Revived-Beta/android_kernel_samsung_exynos7870), branch `twrp-12.1`
- OrangeFox Recovery Project e TeamWin
