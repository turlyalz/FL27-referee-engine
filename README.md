# Referee Engine v0.12.0 (beta)

A Sider module for Football Life 2027. **For offline play only.**

Change how the referee behaves: offside, fouls, penalties, cards, second yellows,
advantage and free kick direction. For both teams, one side, you or the CPU.

## What you can do

- **Play without cards**, or make every foul that gets a card decision a yellow or a red.
- **Change how harsh the referee is.** `strict` moves each decision one step up (foul to
  yellow, yellow to red). `lenient` moves it one step down.
- **Let the game flow.** Switch off fouls or penalties completely, or cancel only a share
  of them.
- **Keep players on the pitch** by turning off second yellow dismissals.
- **Turn off advantage** for ordinary fouls.
- **Make the referee unpredictable** with random cards, or give some free kicks to the
  other team. Free kicks in the defensive box can be protected.
- **Play without offside** (experimental).
- **Favour one side.** Apply a rule only to you, the CPU, the home or the away team, or
  give home and away their own settings, for example a harsh referee for the away team.
- **Change it during a match** from the Sider overlay, without restarting.

## Requirements

- Football Life 2027 with Sider 7 already working.
- A supported `FL_2027.exe`. To check yours, run this in PowerShell from the game folder:

```powershell
Get-FileHash .\FL_2027.exe -Algorithm SHA256
```

Supported results start with `EF263E85` or `64382330`. The installer checks this for you
and changes nothing on any other build.

## Install

1. **Download** `FL27-Referee-Engine-v0.12.0-beta.zip` from the
   [Releases page](https://github.com/turlyalz/FL27-referee-engine/releases).
2. **Extract** the whole zip into its own folder, for example on your desktop. Do not run
   it from inside the zip, and do not extract it into the game folder.
3. **Close** the game and Sider.
4. **Double-click `Install.cmd`.** Windows may warn you about a downloaded script. If you
   got it from this page, choose **More info**, then **Run anyway**.
5. **Enter your game folder** (the one containing `FL_2027.exe`), for example
   `D:\Games\SP Football Life 2027`, and press Enter.
6. When you see "Referee Engine installed", start Sider, then the game.

A new install changes nothing in the game: every rule starts as the game's own.

**Check it works:** start a match, press Space, then press 1 until "Referee Engine" appears.

**Updating:** download the new zip and run `Install.cmd` again. Your settings are kept.

### Install by hand

1. Close the game and Sider, and back up `SiderAddons\sider.ini`.
2. Copy the `SiderAddons` folder from the download into your game folder. When updating,
   keep your own `referee_engine\config.ini`.
3. In `SiderAddons\sider.ini` set:

```ini
lua.enabled = 1
luajit.ext.enabled = 1
overlay.enabled = 1
```

4. Add this line after your other `lua.module` lines:

```ini
lua.module = "referee_engine.lua"
```

## Use

In a match, press Space to open the Sider overlay, then press 1 until you see
"Referee Engine".

```text
  Up / Down          choose a setting
  Left / Right       change it (- and = also work)
  Page Up / Down     change page
  8                  settings for all matches, the home team or the away team
```

Changes are saved to `SiderAddons\referee_engine\config.ini`. Saving from the overlay
removes comments from that file.

## Settings

```text
  Offside                  original or disabled
  Fouls, Penalties         original, disabled, or cancelled at random (with a chance)
  Advantage                original or disabled
  Card decisions           original, none, yellow, red, strict, lenient, random
  Second yellow dismissal  original, disabled, or random
  Delayed cards            original, disabled, or random
  Free kick reversal       chance that a free kick goes to the other team
  Team filters             both, user, cpu, home, away (the team that offended)
```

## Known limits (this is a beta)

- Offside "disabled" is experimental. Players may still behave as if the rule applied:
  defenders may raise a hand and stop following, and the CPU may still try to stay onside.
- Random chances are rolled each time the game checks a decision, which can be more than
  once for one incident, so the real odds may differ from the number set.
- Fouls and delayed cards are separate. To remove all cards for fouls you cancel, set both.
- Penalties cannot be reversed to the other team.
- Effects on career mode and player statistics have not been checked.

## Uninstall

Double-click `Uninstall.cmd`, or remove the `lua.module = "referee_engine.lua"` line
from `sider.ini`. Restart the game.

## Reporting a problem

Send sider.log, your config.ini, the SHA256 of your FL_2027.exe, and what happened.

## Credits

Sider by juce. Referee Engine is an unofficial fan-made module, not affiliated with
Konami or the makers of Football Life.
