# Insaniquarium Deluxe on Windows 11: fullscreen and language fix

**[Leer en español](README.md)**

Fixes two problems with the Steam version of *Insaniquarium Deluxe*:

| Problem | With the fix |
|---|---|
| The screen flashes, keeps changing size and the game crashes | Runs in fullscreen, no flashing |
| Spanish (or another language) gives *Fatal Error: Invalid partner properties signature!* | Runs in the language you picked in Steam |

It does not patch the game itself, needs no administrator rights and can be undone.

## Automatic install

You need Insaniquarium Deluxe installed from Steam.

1. **Pick the language in Steam.** Right-click the game → *Properties* → *General* → *Language*. Wait for the download to finish. Skip this step if you want English.

   ![Language list in Steam](imagenes/idioma-steam.png)

2. **Close the game** if it is running.
3. **[Download the ZIP](https://github.com/Legarda69/insaniquarium-windows11-fix/archive/refs/heads/main.zip).**
4. **Extract the ZIP:** right-click → *Extract All* → *Extract*. Don't run it from inside the ZIP.
5. **Open the folder that appears and double-click `Instalar.bat`** ("install"). Windows warns that it could not verify the publisher: click *Run*. This happens with any downloaded file that is not signed. If you want to check it first, open it in Notepad.

   Some PCs show *"Windows protected your PC"* instead. There, click *More info* → *Run anyway*.

6. **Start the game from Steam.**

When it works, it looks like this:

```text
Game found: c:\program files (x86)\steam\steamapps\common\Insaniquarium Deluxe
1/5 Downloading cnc-ddraw from its official page...
2/5 Making a backup...
3/5 Fixing fullscreen...
4/5 Removing harmful compatibility modes...
5/5 Fixing the language...

Done! Start Insaniquarium from Steam.
If you change the language in Steam, run Instalar.bat again.
```

If you change the language in Steam later, run `Instalar.bat` again.

## Doing it by hand

### 1. Open the game folder

In Steam: right-click the game → *Manage* → *Browse local files*. It is usually this one:

```text
C:\Program Files (x86)\Steam\steamapps\common\Insaniquarium Deluxe
```

### 2. Remove the compatibility modes

Right-click `Insaniquarium.exe` → *Properties* → *Compatibility*. Many old guides ask you to tick these three boxes. With this fix they must be **unticked**:

- *Run this program in compatibility mode for: Windows XP*
- *Run in 640 x 480 screen resolution*
- *Disable fullscreen optimizations*

### 3. Fix fullscreen

1. Download [cnc-ddraw](https://github.com/FunkyFr3sh/cnc-ddraw/releases) and extract it. You only need `ddraw.dll`.
2. Download [`ddraw.ini`](ddraw.ini) from this project. It is already configured.
3. Copy **both files into both folders**:

   | Folder | When the game uses it |
   |---|---|
   | `C:\ProgramData\PopCap Games\Insaniquarium` | English version |
   | The game folder (step 1) | Spanish version |

   `ProgramData` is hidden. Paste the path into the Explorer address bar to get there. Create the folder if it does not exist.

### 4. Fix the language

Pick the language in Steam first. Then, in the game folder:

1. Rename `Insaniquarium.exe` to `Insaniquarium_english.exe`.
2. Make a copy of `insaniquariumdeluxe.exe`.
3. Name the copy `Insaniquarium.exe`.

### 5. Check the in-game options

Keep fullscreen on and hardware acceleration (3D) off.

## Why it happens

**Fullscreen.** The game is from the mid-2000s. In fullscreen it asks for 640 x 480 with 16-bit colour, a mode Windows 11 can only emulate. Windows takes the screen away, the game asks for it again, and this repeats. The game is still loading its images meanwhile, and that is when it crashes. [cnc-ddraw](https://github.com/FunkyFr3sh/cnc-ddraw) works as a translator: it shows the game in a window the size of your monitor and leaves the resolution alone.

**Language.** The game ships two almost identical programs. When you change the language, Steam updates `InsaniquariumDeluxe.exe`, but the *Play* button starts `Insaniquarium.exe`, which is still in English and rejects the other language's files.

## Common problems

| What happens | What to do |
|---|---|
| The *Fatal Error* is back | Steam repaired the files or you changed the language. Run `Instalar.bat` again |
| It still flashes | If you ticked the boxes through *Change settings for all users*, untick them there by hand |
| It says `ddraw.dll` is missing | Your antivirus may have removed it. Check its history |
| *Unable to load Steam.dll* | Copy `Steam.dll` from the Steam folder into the game folder. The script already does this if it is missing |
| My save is gone | Saves are separate: English in `C:\ProgramData\Steam\Insaniquarium\userdata`, Spanish in the game's `userdata` folder |
| I want to play in a window | Press `Alt + Enter`. Press it again to go back to fullscreen |
| Black bars on the sides | Normal, the game is 4:3. To stretch it, change `maintas=true` to `maintas=false` in both `ddraw.ini` files |

## Uninstall

Double-click `Desinstalar.bat` ("uninstall"). It puts everything back as it was and does not touch your saves.

## What the script does

- Downloads cnc-ddraw 7.1 from its official page and checks its SHA-256 to make sure it is the same file that was tested.
- Makes a backup in `%LOCALAPPDATA%\InsaniquariumFix`.
- Copies `ddraw.dll` and `ddraw.ini` into the two folders above.
- Copies `InsaniquariumDeluxe.exe` over `Insaniquarium.exe`, and `Steam.dll` into the game folder if it is missing.
- In the Windows registry, for your user only: removes the game's compatibility modes, turns fullscreen on and 3D acceleration off.

It is all in [`insaniquarium-fix.ps1`](insaniquarium-fix.ps1).

## Tested on

- Windows 11 Pro 26H2 (build 26300), NVIDIA RTX 5060 Ti and a 3440 x 1440 monitor, in December 2026.
- The Steam game in English (version 1.1) and Spanish (version 1.0): starting it, entering a level, using the menus, switching to a window and quitting.
- Installing, uninstalling, installing again and changing the language in Steam. Saves were left intact.

Not tested yet: Windows 10, and the game in French, German and Italian. It should work the same way, but that is not confirmed.

Did it work for you? Did it fail? Tell me in [Issues](https://github.com/Legarda69/insaniquarium-windows11-fix/issues). If it failed, paste the contents of `registro.txt`, which is created next to the script.

## Credits

- [cnc-ddraw](https://github.com/FunkyFr3sh/cnc-ddraw) by FunkyFr3sh is what fixes the screen. This project only downloads and configures it.
- Using the other `.exe` for the language error was already suggested in Steam community guides, such as [this one in French](https://steamcommunity.com/sharedfiles/filedetails/?id=2426763436).
- The research and the script were made with help from Claude, Anthropic's AI.

This is an unofficial project and contains no game files. *Insaniquarium* belongs to PopCap Games and Flying Bear Entertainment.

[MIT](LICENSE) license.
