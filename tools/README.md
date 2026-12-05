# Generator scripts

Everything here runs on Windows PowerShell 5.1 with nothing extra installed. Each script draws its themes with System.Drawing and writes `.tr` files plus a `_preview.png` for each.

```powershell
.\makethemes5.ps1 -OutDir ..\out                 # build every theme in the script
.\makethemes5.ps1 -OutDir ..\out -Only Campfire  # build just one
.\makethemes5.ps1 -OutDir ..\out -Frames 120     # shorter loop (default 240 frames = 10 s)
```

Keep the scripts together in one folder: each one loads the shared drawing helpers from the script before it.

| Script | Themes |
|---|---|
| `maketheme-aurora.ps1` | AuroraDash (standalone; takes `-OutTr` and `-OutPreview`) |
| `makethemes2.ps1` | SynthwaveGrid, MatrixTerminal, EmberGauges, OceanClock |
| `makethemes3.ps1` | ForestMist, SakuraLake, NeofetchTerm, TilingWM |
| `makethemes4.ps1` | OrbitPlanets, Aquarium, PixelQuest, DayNight |
| `makethemes5.ps1` | RaceDash, CyberCity, Campfire, NeonEqualizer |
| `makethemes6.ps1` | ViceSunset |
| `makethemes7.ps1` | ReactorHUD, SnowCabin, LofiDesk, Cassette |
| `makethemes8.ps1` | WizardCastle, CandleHall, ParchmentMap, PotionLab |
| `makethemes9.ps1` | ArmorCore, ComicPop, WebCity, CosmicGems |
| `makethemes10.ps1` | GothicNight, SpeedStorm, EmeraldRing, MetroSunrise |
| `makethemes11.ps1` | WarpDrive, RainyWindow, DesertDunes, CircuitBoard, LanternFestival |

Other tools:

| Script | What it does |
|---|---|
| `dump-theme.ps1` | Prints the text items and settings stored in a `.tr` file. Use `-Skip 4` for `.tr` files. |
| `makegifs.ps1` | Renders an animated GIF preview for each `.tr` file. Needs `ffmpeg` (pass its path with `-Ffmpeg`). |

## How a theme is defined

Each theme is three script blocks passed to `Build-Theme`:

1. **Background** - draws one animation frame for a time `t` between 0 and 1. Everything moves with whole-number frequencies so frame 240 lines up with frame 0 and the loop is seamless.
2. **UI layer** - drawn once: panels, labels and other static artwork that sits on top of the animation.
3. **Elements** - the live text items (`Add-Clock` for time, weekday and date; `Add-S x y main sub size colour` for a sensor). Positions are the centre of the text.