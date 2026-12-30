# Plantilla de documentacion (rellenada para cannong)

Esta es la plantilla que se le da a Buffy (y que el capitan usa cuando toque
documentar). El bloque de abajo es el prompt literal con los valores puestos.

```text
Documenta todo mi progreso con el port de Cheip OS al Xiaomi Redmi Note 9T (cannong)
(codename esperado: xiaomi-cannong, confírmalo con `adb shell getprop ro.product.device`).
Repo oficial: https://github.com/cheipstudio-cmyk/cheip-os
Mi fork: vicentolabs/cheip-os, rama xiaomi-cannong-port
Mantenedor: vicentolabs

0. Antes de escribir, revisa el repo oficial actualizado: README, plantilla de PR,
   devices/ y tools/. Si algo que menciono aquí no existe, dímelo y propón una
   alternativa. No te lo inventes.
1. Reconstruye la historia a partir de commits, logs, notas, fotos y cualquier
   material que te pase. Pregúntame lo que falte. Crea un registro de progreso:
   qué intenté, qué pasó, qué falló y qué queda.
2. Solo lo probado en Xiaomi Redmi Note 9T cuenta como funcionando. Lo no probado va en
   "missing". No copies resultados de otros dispositivos ni de otros ports.
3. Si existe devices/: crea devices/xiaomi-cannong/device.json con
   maintainer = vicentolabs, la versión de Cheip OS probada en "tested", y
   works/missing según la realidad (fingerprint en missing si no funciona).
4. README en primera persona, llano, como alguien que ha tenido el móvil en la
   mano. Sigue https://github.com/blader/humanizer. Incluye Install solo con
   pasos que yo haya ejecutado, y marca los riesgos y el backup previo.
5. Usa "-" y nunca el guion largo. Quita firmas tipo "Generated with ..." o
   "freebuff" IA generate... etc.
6. Fotos reales dentro de devices/xiaomi-cannong/, bien orientadas. No toques los
   originales.
7. Kernel fijado a un commit exacto, con sha512 del tarball verificado en
   build.sh y anotado en kernel/README.md. El boot se llama boot.img.
8. Verifica lo que aplique: tools/device_check.py, sha512sums del APKBUILD y
   `bash -n build.sh`. Di qué no pudiste verificar.
9. Haz commits nuevos sin reescribir los antiguos y pushea a mi fork. Crea o
   actualiza la PR con la plantilla oficial. Antes de marcar la casilla de
   licencia, pregúntame.
10. No toques Waydroid/Android ni pidas ni uses tokens pegados en el chat. Usa
   `gh auth login` o `gh auth refresh` por web.
11. Termina con un resumen: cambios, commit, estado de la PR y checks.
```

Notas:

- `ro.product.device` en este telefono devuelve `cannong` (comprobado con
  `tools/estado.sh` el 2026-12-30). El codename de la carpeta y del `device.json`
  es `xiaomi-cannong` (asi lo piden `devices/<codename>` y `device_check.py`).
- La rama `xiaomi-cannong-port` del fork todavia hay que crearla cuando se
  empiece a tocar `cheip-os`; hasta entonces se confirma con el capitan.
- "tested" solo se pone cuando exista una version concreta de Cheip OS vista en
  el telefono. Hoy no hay ninguna: no se pone.
