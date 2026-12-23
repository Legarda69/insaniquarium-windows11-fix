# Insaniquarium Deluxe en Windows 11: pantalla completa y en español

**[Read this in English](README.en.md)**

Arregla dos problemas de la versión de Steam de *Insaniquarium Deluxe*:

| Problema | Con el arreglo |
|---|---|
| La pantalla parpadea, se agranda y se achica, y el juego se cierra con un error | Abre en pantalla completa, sin parpadeos |
| En español (u otro idioma) sale *Fatal Error: Invalid partner properties signature!* | Abre en el idioma que elegiste en Steam |

No modifica el juego por dentro, no pide permisos de administrador y se puede deshacer.

## Instalación automática

Necesitas tener Insaniquarium Deluxe instalado desde Steam.

1. **Elige el idioma en Steam.** Clic derecho en el juego → *Propiedades* → *General* → *Idioma* → *Español de España*. Espera a que termine la descarga. Si lo quieres en inglés, sáltate este paso.

   ![Lista de idiomas del juego en Steam](imagenes/idioma-steam.png)

2. **Cierra el juego** si está abierto.
3. **[Descarga el ZIP](https://github.com/Legarda69/insaniquarium-windows11-fix/archive/refs/heads/main.zip).**
4. **Extrae el ZIP:** clic derecho → *Extraer todo* → *Extraer*. No lo ejecutes desde adentro del ZIP.
5. **Abre la carpeta que aparece y haz doble clic en `Instalar.bat`.** Windows avisa que no pudo comprobar el editor: pulsa *Ejecutar*. Pasa con cualquier archivo descargado que no tenga firma. Si quieres revisarlo antes, ábrelo con el Bloc de notas.

   <img src="imagenes/aviso-windows.png" alt="Aviso de Windows: hay que pulsar Ejecutar" width="430">

   En algunos equipos aparece *"Windows protegió su PC"*. Ahí es *Más información* → *Ejecutar de todas formas*.

6. **Abre el juego desde Steam.**

Cuando sale bien, se ve así:

```text
Juego encontrado: c:\program files (x86)\steam\steamapps\common\Insaniquarium Deluxe
1/5 Descargando cnc-ddraw desde su página oficial...
2/5 Guardando un respaldo...
3/5 Arreglando la pantalla completa...
4/5 Quitando modos de compatibilidad que molestan...
5/5 Arreglando el idioma...

¡Listo! Abre Insaniquarium desde Steam.
Si cambias el idioma en Steam, ejecuta Instalar.bat otra vez.
```

Si más adelante cambias el idioma en Steam, ejecuta `Instalar.bat` otra vez.

## Cómo hacerlo a mano

### 1. Abre la carpeta del juego

En Steam: clic derecho en el juego → *Administrar* → *Ver archivos locales*. Normalmente es esta:

```text
C:\Program Files (x86)\Steam\steamapps\common\Insaniquarium Deluxe
```

### 2. Quita los modos de compatibilidad

Clic derecho en `Insaniquarium.exe` → *Propiedades* → *Compatibilidad*. Muchas guías antiguas piden marcar estas tres casillas. Con este arreglo hay que **desmarcarlas**:

- *Ejecutar este programa en modo de compatibilidad para: Windows XP*
- *Ejecutar con una resolución de pantalla de 640 x 480*
- *Deshabilitar optimizaciones de pantalla completa*

![Las tres casillas marcadas, que hay que desmarcar](imagenes/compatibilidad.png)

### 3. Arregla la pantalla completa

1. Descarga [cnc-ddraw](https://github.com/FunkyFr3sh/cnc-ddraw/releases) y extráelo. Solo necesitas el archivo `ddraw.dll`.
2. Descarga el [`ddraw.ini`](ddraw.ini) de este proyecto, que ya viene configurado.
3. Copia **los dos archivos en las dos carpetas**:

   | Carpeta | Cuándo la usa el juego |
   |---|---|
   | `C:\ProgramData\PopCap Games\Insaniquarium` | Versión en inglés |
   | La carpeta del juego (paso 1) | Versión en español |

   `ProgramData` está oculta. Para entrar, pega la ruta en la barra de direcciones del Explorador. Si la carpeta no existe, créala.

### 4. Arregla el idioma

Primero elige el idioma en Steam. Después, en la carpeta del juego:

1. Cambia el nombre de `Insaniquarium.exe` a `Insaniquarium_ingles.exe`.
2. Haz una copia de `insaniquariumdeluxe.exe`.
3. Ponle a la copia el nombre `Insaniquarium.exe`.

| Archivo | Antes | Después |
|---|---|---|
| `Insaniquarium_ingles.exe` | no existe | el programa en inglés, guardado |
| `insaniquariumdeluxe.exe` | el programa en español | igual |
| `Insaniquarium.exe` | el programa en inglés | copia del programa en español |

### 5. Revisa las opciones dentro del juego

Deja activada la pantalla completa y apagada la aceleración por hardware (3D).

## Por qué pasa

**La pantalla.** El juego es de mediados de los 2000. En pantalla completa pide 640 x 480 con 16 bits de color, un modo que Windows 11 solo puede imitar. Windows le quita la pantalla, el juego la vuelve a pedir y se repite sin parar. Mientras tanto sigue cargando sus imágenes, y ahí se cae. [cnc-ddraw](https://github.com/FunkyFr3sh/cnc-ddraw) hace de traductor: muestra el juego en una ventana del tamaño de tu monitor, sin cambiarle la resolución.

**El idioma.** El juego trae dos programas casi iguales. Al cambiar de idioma, Steam actualiza `InsaniquariumDeluxe.exe`, pero el botón *Jugar* abre `Insaniquarium.exe`, que sigue en inglés y rechaza los archivos del otro idioma.

## Problemas comunes

| Qué pasa | Qué hacer |
|---|---|
| Volvió el *Fatal Error* | Steam reparó los archivos o cambiaste de idioma. Ejecuta `Instalar.bat` otra vez |
| Sigue parpadeando | Si marcaste la compatibilidad con *Cambiar la configuración para todos los usuarios*, desmárcala a mano ahí mismo |
| Dice que falta `ddraw.dll` | Puede que tu antivirus lo haya borrado. Revisa su historial |
| Sale *Unable to load Steam.dll* | Copia `Steam.dll` desde la carpeta de Steam a la carpeta del juego. El script ya lo hace si falta |
| No aparece mi partida | Cada idioma guarda por su lado: en inglés en `C:\ProgramData\Steam\Insaniquarium\userdata` y en español en la carpeta `userdata` del juego |
| Quiero jugar en una ventana | Pulsa `Alt + Enter`. Con las mismas teclas vuelves a pantalla completa |
| Hay barras negras a los lados | Es normal: el juego es casi cuadrado (4:3). Para estirarlo, cambia `maintas=true` por `maintas=false` en los dos `ddraw.ini` |

## Desinstalar

Haz doble clic en `Desinstalar.bat`. Deja todo como estaba antes de instalar y no toca tus partidas.

## Qué hace el script exactamente

- Descarga cnc-ddraw 7.1 de su página oficial y comprueba con su huella SHA-256 que sea el mismo archivo que se probó.
- Guarda un respaldo en `%LOCALAPPDATA%\InsaniquariumFix`.
- Copia `ddraw.dll` y `ddraw.ini` en las dos carpetas de la tabla de arriba.
- Copia `InsaniquariumDeluxe.exe` sobre `Insaniquarium.exe`, y `Steam.dll` a la carpeta del juego si falta.
- En el registro de Windows, solo para tu usuario: quita los modos de compatibilidad del juego, activa la pantalla completa y apaga la aceleración 3D.

Todo está en [`insaniquarium-fix.ps1`](insaniquarium-fix.ps1), que se puede leer completo.

## Probado en

- Windows 11 Pro 26H2 (compilación 26300), NVIDIA RTX 5060 Ti y monitor de 3440 x 1440, en diciembre de 2026.
- El juego de Steam en español (versión 1.0) y en inglés (versión 1.1): abrirlo, entrar a un nivel, usar los menús, pasar a ventana y salir.
- Instalar, desinstalar, volver a instalar y cambiar de idioma en Steam. Las partidas quedaron intactas.

Falta probarlo en Windows 10 y con el juego en francés, alemán e italiano. Debería funcionar igual, pero todavía no está confirmado.

¿Te funcionó o te falló? Cuéntalo en [Issues](https://github.com/Legarda69/insaniquarium-windows11-fix/issues). Si falló, copia ahí el contenido de `registro.txt`, que se crea junto al script.

## Créditos

- [cnc-ddraw](https://github.com/FunkyFr3sh/cnc-ddraw), de FunkyFr3sh, es el programa que arregla la pantalla. Este proyecto solo lo descarga y lo configura.
- La idea de usar el otro `.exe` para el idioma ya aparecía en guías de la comunidad de Steam, como [esta en francés](https://steamcommunity.com/sharedfiles/filedetails/?id=2426763436).
- La investigación y el script se hicieron con ayuda de Claude, la IA de Anthropic.

Este proyecto no es oficial y no incluye ningún archivo del juego. *Insaniquarium* es de PopCap Games y Flying Bear Entertainment.

Licencia [MIT](LICENSE).
