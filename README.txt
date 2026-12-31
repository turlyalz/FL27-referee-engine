REFEREE ENGINE v0.12.0 (beta)
A Sider module for Football Life 2027
======================================

Change how the referee behaves: offside, fouls, penalties, cards, second yellows,
advantage and free kick direction. For both teams, one side, you or the CPU.

For OFFLINE play only.


REQUIREMENTS
------------
- Football Life 2027 with Sider 7.
- A supported FL_2027.exe. The module works on specific builds of the game. To check
  yours, run this in PowerShell from the game folder:

      Get-FileHash .\FL_2027.exe -Algorithm SHA256

  Supported results start with EF263E85 or 64382330.
  On other builds the module is not expected to load: it checks the game's code
  before changing anything and stops if it does not match.


INSTALL
-------
1. Close the game and Sider.
2. Extract the whole zip into its own folder (not into the game folder).
3. Double-click Install.cmd and type or paste your game folder.

The installer checks your game build, copies the files, keeps your settings if you
already have them, backs up sider.ini and adds the module to it.

By hand instead: copy the SiderAddons folder into your game folder (keep your own
referee_engine\config.ini), then in SiderAddons\sider.ini set

      lua.enabled = 1
      luajit.ext.enabled = 1
      overlay.enabled = 1

and add this line after your other lua.module lines:

      lua.module = "referee_engine.lua"

A new install changes nothing: every rule starts as the game's own.


USE
---
In a match, press Space to open the Sider overlay, then press 1 until you see
"Referee Engine".

  Up / Down          choose a setting
  Left / Right       change it (- and = also work)
  Page Up / Down     change page
  8                  settings for all matches, the home team or the away team

Changes are saved to SiderAddons\referee_engine\config.ini. Saving from the overlay
removes comments from that file.


SETTINGS
--------
  Offside                  original or disabled
  Fouls, Penalties         original, disabled, or cancelled at random (with a chance)
  Advantage                original or disabled
  Card decisions           original, none, yellow, red, strict, lenient, random
  Second yellow dismissal  original, disabled, or random
  Delayed cards            original, disabled, or random
  Free kick reversal       chance that a free kick goes to the other team
  Team filters             both, user, cpu, home, away (the team that offended)


KNOWN LIMITS (this is a beta)
-----------------------------
- Offside "disabled" is experimental. Players may still behave as if the rule
  applied: defenders may raise a hand and stop following, and the CPU may still try
  to stay onside.
- Random chances are rolled each time the game checks a decision, which can be more
  than once for one incident, so the real odds may differ from the number set.
- Fouls and delayed cards are separate. To remove all cards for fouls you cancel,
  set both.
- Penalties cannot be reversed to the other team.
- Effects on career mode and player statistics have not been checked.


UNINSTALL
---------
Double-click Uninstall.cmd, or remove the lua.module = "referee_engine.lua" line
from sider.ini. Restart the game.


REPORTING A PROBLEM
-------------------
Send sider.log, your config.ini, the SHA256 of your FL_2027.exe, and what happened.


CREDITS
-------
Sider by juce. Referee Engine is an unofficial fan-made module, not affiliated with
Konami or the makers of Football Life.
