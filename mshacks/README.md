# mshacks â€” MapleStory tutorial island leveler

An AutoIt bot for the `maplestorycw` client (`D:\Program Files (x86)\maplestorycw`).
It grinds Maple Island until you level up: it finds mobs on the minimap, walks to
them, attacks, loots, drinks potions, pushes through NPC dialogs, and revives if you
die. Everything is done from the outside â€” screen pixels in, keyboard events out.
No memory reads, no DLL injection, no anti-cheat interaction.

Calibrated against the live client on this machine: **1366x768 windowed**, classic
HUD (HP/MP/EXP bars bottom-left, minimap top-left).

---

## Quick start

1. Start MapleStory, log in, be **in-game on Maple Island** with the character visible.
2. Leave the client **windowed** (1366x768 is what the shipped config expects).
3. Open the minimap (it is open by default; `M` toggles it).
4. Run `run_bot.cmd` and accept the UAC prompt â€” the bot window opens.
5. Press **Start**. The bot brings MapleStory forward and begins.

```
STATE   RUNNING - HUNT                 (green)
        HP   98%  MP 100%  EXP  51%  mobs 3
        level-ups 0  uptime 00:04:12  input focus
```

* **Pause / Resume** button (or `Ctrl+Alt+P`)
* **Stop** button (or `Ctrl+Alt+Q`)
* **Calibrate** button â€” opens the calibration overlay and pauses the bot while it is
  open (it resumes when you close the tool)
* **Map** button â€” downloads the current map's foothold/rope graph and monster
  sprites from maplestory.io (see below)
* **Logs** button opens `%LOCALAPPDATA%\MSHack\logs`
* `stop_bot.cmd` kills everything if the window is not reachable

The bot never *sends* input to a window other than the game. With the shipped
`AutoFocus=1` it takes the focus back when something else steals it (this client
only reads the active window); with `AutoFocus=0` it switches to
`RUNNING - NOT FOCUSED`, sends nothing, and resumes the moment you click the game
again.

If Start logs `gauge auto-detect failed`, the character is not in-game yet â€” run
`run_selftest.cmd` for a detailed vision report.

---

## Input, focus and minimizing

This client reads raw device input, not window messages: posting `WM_KEYDOWN`
straight to the window does not move the character (verified with a probe against
the live client). In practice that means **MapleStory must be the active window
while the bot plays** â€” the same as if a person were at the keyboard.

* with `AutoFocus=1` (shipped) it takes the focus back within a second, the way it
  does at Start; with `AutoFocus=0` it **auto-pauses** the moment you click another
  window and sends nothing;
* keys are only sent while the game is the active window, and every mouse click is
  bounds-checked against the client rectangle (a wrong origin can never click
  into your editor);
* `Ctrl+Alt+P` pauses/continues, `Ctrl+Alt+Q` stops, and `stop_bot.cmd` kills it.

**Minimizing:** a minimized game window is not rendered (a capture of it is black)
and it cannot be focused, so there is no way to play it in the background â€” that is
a property of the client, not of the bot. Two options:

* `AutoRestore=0` (default): the bot shows `MINIMIZED` and waits; restore the
  window and it continues where it left off.
* `AutoRestore=1`: the bot restores the window itself and keeps playing (this takes
  the focus back).

`[Input] Mode=background` exists for clients that do accept posted keys: it sends
`WM_KEYDOWN` to the game window without focusing it. It is off by default because
this client ignores it.

---

## What it actually does

Every tick (~300â€“400 ms of vision, continuous input):

| Layer | Source | Used for |
|---|---|---|
| HP / MP / EXP | gauge pixels at the bottom-left | potion timing, safe spot, level-up detection |
| Motion sensor | two frames 450 ms apart, diffed | finding monsters before they touch you, checking a rest spot |
| Minimap | yellow dot = you, pure-red dots = mobs | long-range target, safe spot |
| Input | `A` attack, arrows, `SPACE` jump, `S` loot, `ALT` talk | moving and fighting |

Combat loop:

1. **The minimap dot is the target.** It is the client's own marker and the only
   long-range source that is always right. Only a dot on the character's **own row**
   (`|dy| <= 3` minimap px; one pixel is metres on this wide map) is chaseable —
   there is no pathing to another platform.
2. A creature the motion sensor sees **within 95 px on the same row** (< 30 px
   vertically) is used to aim the swing. Farther screen clusters are only followed
   when the minimap shows no dot at all (maps without markers).
3. The bot does not cross a portal to reach a dot or a creature: portal markers read
   from the minimap act as walls (`PortalBetween`, and `MoveToward` refuses to step
   onto one). This is what kept it walking into the town portal at the map edge.
4. **Cleared the platform → it goes up.** After ~9 s with nothing reachable it
   scans for a rope/ladder in view, walks to it and climbs (`act=platform-hop`),
   whether or not the minimap shows a dot up there. The strand has to *reach the
   character's level* (the scan returns its vertical extent): a rope whose base is more than a jump (150 px) above the platform is rejected
   **at scan time** (`climb: strand at N is above this level`) and that x is ignored
   for 6 s; one hanging within a jump (200 px) is tried with a jump + Up, and the patrol itself now walks with running jumps so a step up to the next ledge can be climbed.
   If Up does nothing twice the same skip applies (`rope-unreachable`). It also
   refuses to walk into a portal or off the edge while searching (`SafeDir`),
   unless `[Bot] CrossPortal=1` and the search is active — then it may cross once
   to reach a rope on the other side (`map: crossed a portal while looking for a
   rope`) and hunts there instead of walking straight back.
5. Every few seconds it **stops and looks** (two frames, still camera). A swing only
   happens at a sensed creature, at a minimap dot, or at the side a hit came from.
6. Close (`EngagePixels` on the minimap, or 70 px on screen) → face it and swing 1–2
   hits. If the same "creature" survives 6 actions without EXP moving, it is an NPC
   and the bot moves on.
7. Every ~3 s: `S` (loot). Every ~10 s: `ALT` (NPC dialog / quest prompt).
8. HP below `PotionBelowPercent` -> drink. HP 0 -> press ALT and click the revive
   dialog, then resume. No EXP for 160 s -> spam ALT and patrol wider.

Stuck handling: if the minimap dot has not moved for 4 s while a direction is held,
that side is marked as a wall for 5 s, the bot presses Up — unless it is standing on
a portal (Up is the portal key too) — and if the dot then rises it is on a rope and
climbs to the top instead of stepping off. Otherwise it hops, and immediately backs
off the other way instead of waiting for every third attempt.

## Monster detection — three sources

1. **Motion sensor (close combat).** Monsters idle-animate: they bob,
   blink and crawl. The terrain does not (on this map's static background). While the
   character stands still, the bot captures the play area twice, 450 ms apart, and
   diffs them on a 6 px grid. Changed cells are clustered; a cluster must be
   18–120 px wide and 18–130 px tall, which rejects single-pixel noise, swaying
   foliage and whole-platform shadows. The player's own box is skipped, and a blob with a white name tag under it (another player, an NPC) is skipped too.
   Every
   cluster is a creature, and the nearest one on the player's level becomes the
   target — so the bot attacks **before** it is hit.

   The look runs every ~3 s of bot time, in or out of combat, and costs about 1 s
   (three captures and two diffs). It only scans a band around the character's own
   row (±120/+90 px): the full screen contains animated background bands (clouds,
   water) that a diff reports as creatures. A whole-screen frame diff is only valid
   while the camera is still, so the look proves it twice: the two frames 120 ms
   apart must match, and the frames *across* the 450 ms gap must match as well.
   As a second guard, a look that reports more than 10 clusters is discarded.

   The sensor needs the character's screen position to aim. Three sources, in
   order: the captured player core when it matches (exact), the **camera model**
   while the minimap dot is away from the map edges (the client keeps the character
   centred, so the centre of the view is correct and no blue decoy can steal the
   position), and the hair blob searched only ±220 px around the last known spot at
   the edges, where the camera clamps and the character is off-centre.

   The sensor also decides whether a sighting is worth walking to: with a minimap
   dot present, only a creature within 95 px on the same row (from 25 px above to
   40 px below) is used to aim; farther clusters are ignored so a stale screen
   position cannot drag the character across the map. With no dot at all, the
   sensor may lead the way across the screen.

   The same measurement answers "is this platform safe?": in the safe spot the bot
   looks at its own level, and if something is bobbing within 280 px it walks away
   instead of resting. If a creature is already on top of it, it swings (backing
   off one step does not help). A spot where it got hit while resting is remembered
   as bad for 60 s, so it does not bounce back to the same place.

2. **Minimap dots (the target).** The client draws some monsters as small pure-red
   squares (around `#DD0000`–`#FF0000`) with a dark `#333333` frame. The bot scans
   the minimap on a 3 px grid for `r>=200, g<=75, b<=75`, then keeps only blobs with
   a ring of dark neutral pixels. The strict red matters: orange/brown map artwork
   (`192,112,49`) passed the older `r>140` test and produced phantom monsters. The
   player is the yellow dot (`255,221,68`) inside a dark ring; yellow samples are
   clustered so a yellow flower cannot drag the player position.

   Not every monster draws a dot on this server (only some do), and a monster
   standing on the player is hidden *under* the yellow dot. That is why dots are the
   long-range source and the sensor is what actually finds nearby mobs.

3. **Playfield sprites (optional, off by default).** If `[Vision] MobTemplates` is
   set, the bot also matches those patches inside the play area (y 140 → H-130).
   Capture one with **Ctrl+Alt+7**; the tool saves the central 16×16 patch, not the
   64×64 square with background. A patch only matches the animation frame it was
   captured from (an idle monster blinks and the match is gone), and the v83 sprites
   from maplestory.io do not match this server's recolored monsters — hence the
   shipped list is empty. The sensor above is more reliable.

   `tools\ProbeVision.au3` tests templates against a saved frame and prints every
   hit at tolerances 8–48, without sending input:

   ```
   "C:\Program Files (x86)\AutoIt3\AutoIt3.exe" tools\ProbeVision.au3
   ```

---

## Reading the log

Every behaviour change writes one line (plus a heartbeat every 3 s and a `stats`
line every 30 s):

```
look: 2 creature(s): (865,566) (1241,566)
act=seen-mob    dx=197 dy=66 hp=88 screen=2 player=668,500 src=hair
act=hit-screen  dx=42 dy=3 hp=82 screen=2
act=attack      dist=4.2 dx=-3 dy=1  mob=176,21 hp=82 exp=51 mobs=2
act=walk        dist=31.0 dx=30 dy=2 mob=206,23 hp=82 exp=51 mobs=2
act=hit-back    hp=81 dir=-1
act=safe-flee   hp=29 dx=210
act=corner-fight hp=17 dx=8
act=safe-bad    hp=28 x=57
act=safe-rest   hp=24 nearest=41.0 need=30
act=sweep       dir=-1 hp=88 mobs=0 screen=0
stats hp=82 mp=100 exp=51 mobs=3 screen=0 lvl+1 action=attack uptime=12m
```

`dx/dy` are minimap pixels to the target; `path=i/n` is A* progress and `goal`
the target node (only with map data). `look:` is the motion sensor reporting what it
saw (printed only when the count changes); `seen-mob` is walking to a creature it
saw on screen, `hit-screen` is swinging at one within reach; `hit-back` means it is
being hit and swings at that side; `safe-flee`/`corner-fight`/`safe-bad` mean a rest
spot was rejected because a creature was near, on top of the character, or because
the bot had just been hit there; `sweep` is the patrol step.

---

## Safe spot when HP drops

When HP falls to **`SafeBelowPercent` (35%)**, the bot stops fighting:

1. If it is being hit, it runs the other way (away from the nearest dot, or from
   the side the last hit came from) instead of standing in the damage. Each hit
   triggers **one running jump**, so it can hop onto the adjacent platform — the
   old 2 s window made it jump two or three times, land on the empty platform and
   then hop straight off it into the mobs. If the next hit arrives within 3 s the
   side is **reversed**, so it tries the other platform instead of repeating the
   same bad landing. Edge and portal margins are 25/22 px because a jump covers
   about 40 px.
2. It **looks** at its own platform (motion sensor). If something is bobbing within
   280 px on its level, it walks away from it and looks again — a creature on the
   platform means this is not a resting place, whether or not the minimap shows a
   dot for it. If a creature is already on top of it (`|dx| <= 12`), backing off one
   step will not help, so it fights (`act=corner-fight`).
3. When the platform reads clear, it picks the emptiest minimap x (`BestSafeX`)
   using the red dots, walks there, and stands still (`RUNNING - SAFE SPOT`).
   A spot where it got hit while resting is remembered as bad for 60 s, so it does
   not bounce back to it.
4. If a mob wanders close again it looks, sees it, and moves away.
5. Between 11% and 25% HP, once the platform reads clear, it **looks for a
   rope/ladder** (below 10% it keeps running while anything is still hitting it,
   and only stands still after 4 s without damage - regeneration continues while
   moving on this server): a column scan finds the bright twisted beige strands
   (tree bark is darker), and the bot walks toward the **nearest** one. Up is only
   pressed when that strand is within 14 px - pressing Up blindly along the platform is how it
   used to walk into a portal. If the minimap dot rises, it is on a rope and keeps
   climbing
   (`act=climb`); the top is another platform, and hanging is out of reach of ground
   monsters. Vitals are read during the climb: a monster at the rope's base can hit
   a climbing character, so the climb stops if HP drops while ascending. It reverses
   at a wall and gives up after 30 s.
6. Healing: the configured heal key is pressed when HP is under
   `SafeResumePercent`, and every few seconds at `CriticalPercent` — not on a blind
   2-minute timer any more. If `[Keys] Potion` is set, potions are drunk under
   `PotionBelowPercent`.
7. It resumes hunting when HP is back above `SafeResumePercent` (60%), or after 45 s
   if HP cannot recover (e.g. no potions left) — then it hunts carefully at low HP.
   Exception: under 20% with no potion key it keeps avoiding combat for up to
   150 s instead of resuming at a level where one hit kills it.

So "safe" is measured, not guessed: the bot only settles where the sensor sees no
animated creature on its level. It cannot enumerate platforms the way map data would
(no v83 layout matches this server), but it can clear the platform it is on, and it
remembers where it was previously disturbed.

**HP cannot recover without input.** If the log prints
`WARN: no potion key is set`, the character has no way back up except the heal key
and whatever natural regeneration this server gives — set `[Keys] Potion` to a
quickslot with red potions before leaving it unattended.

It also has:
* **focus safety** — it only sends keys while the MapleStory window is the active
  window; alt-tabbing auto-pauses it, minimizing it pauses it, and a lost game window
  stops it. All mouse clicks are bounds-checked against the client rectangle;
* stuck recovery — if the minimap dot has not moved for 4 s while a movement key is
  being held, it jumps, reverses, and tries a rope. Standing still to swing or rest
  no longer counts as stuck (that used to make the bot rope/jump mid-fight);
* humanization — every delay is randomized, and it idles for a few seconds every
  1–3 minutes;
* a log file per run in `logs\` (state changes, level-ups, damage taken, errors).

---

## Portals and map changes

The minimap draws portals as bright cyan-blue rings; the bot reads their positions
the same way it reads monster dots. It uses them to **stay off portals during a
hunt**: if it is standing on one it steps off (`act=portal-away`), patrol and flee
do not step onto one, and the rope/ladder search only presses Up at a detected
strand. A town full of portals is therefore not the trap it used to be.

The minimap picture also identifies the map. When it changes — confirmed over two
checks, so another player's dot crossing a sample point cannot fake it — the bot
remembers the minimap position where it arrived and logs
`map: changed (portal) - return point x,y`.

* If it is hurt, it keeps healing on the new map (the safe-spot logic is unchanged).
* When HP is back to `SafeResumePercent`, or immediately if it was never hurt, it
  walks back to that spot and presses Up — once every 2.5 s, not every tick, because
  in a town the same key opens different portals.
* The attempt gives up after 12 s and **pauses returns for 60 s**, so a town full of
  portals cannot bounce the bot between maps.
* Rest-spot memory is cleared on a change, because those coordinates are per map.

During a hunt, portal markers act as walls: a dot on the far side is skipped, the
walk never steps onto one, and the stuck handler does not press Up while standing on
one. That is what kept dragging the character into the town portal at the map edge.

## Potions

By default no potion key is set, so the bot only retreats when HP is low.
To enable potion drinking:

1. In game, drag a red potion onto a shortcut slot (the Shift/Ctrl/Alt grid,
   bottom-right) and note the key.
2. Put that key in `config\tutorial.ini` — every value is optional, defaults are in the code.

```ini
[Keys]
Attack=a           ; AutoIt Send syntax (this client uses A to attack)
MoveLeft={LEFT}
MoveRight={RIGHT}
Jump={SPACE}
Up={UP}
Pickup=s
Interact={ALT}
Potion=            ; empty = disabled
HealSkill=f        ; pressed every HealEveryMs +/- HealJitterMs

[Combat]
EngagePixels=8     ; minimap pixels: stop walking and swing
MaxChasePx=55      ; chase mobs up to this far, then walk toward them
BurstMinMs=180
BurstMaxMs=600
AttackGapMinMs=520
AttackGapMaxMs=720
JumpChance=15
PotionBelowPercent=45
; --- safe spot ---
SafeSpot=1         ; 0 = never retreat
SafeBelowPercent=35
SafeResumePercent=60
SafeDistancePx=30  ; no mob dot closer than this = safe
CriticalPercent=10
HealEveryMs=120000
HealJitterMs=10000

[Hud]              ; measured on the 1366x768 client
HpX1=504
HpX2=606
MpX1=612
MpX2=714
ExpX1=725
ExpX2=827
BarY=760

[Minimap]
X=5                ; the whole map picture, not a slice of it
Y=70
W=201
H=136
Step=3             ; pixel scan step

[Vision]           ; optional button templates (see below)
OkTemplate=templates\ui_ok.png
ReviveTemplate=templates\ui_revive.png
CheckEveryMs=1500
Tolerance=25
MobTemplates=      ; templates\mob_*.png, separated by |  (Ctrl+Alt+7)
MobTolerance=20
LookEveryMs=3000   ; how often the motion sensor runs (needs a still camera)
MotionGapMs=450    ; gap between the two frames it diffs
PlayerCore=        ; templates\player_core.png (Ctrl+Alt+9) - optional

[Ui]
Hud=0              ; 1 = also show the small tooltip HUD beside the game

[Map]
Id=0               ; maplestory.io map id (Map button); 0 = heuristic movement
Sprites=0          ; download the map's monsters as sprite templates
UseGraph=0         ; A* over the foothold/rope graph

[Maps]
; written automatically by the Map button: minimap-fingerprint=map-id

[Input]
; focus (default) = the game must be the active window
; background      = post key messages, no focus needed (this client ignores them)
Mode=focus

[Bot]
DryRun=0           ; 1 = log intended actions, send nothing
AutoRestore=0      ; 1 = un-minimize the game and keep playing
AutoFocus=1        ; 1 = take the focus back when another window steals it
CrossPortal=0      ; 1 = a platform search may cross a portal to reach a rope
```

### Dry run

`DryRun=1` logs every would-be key press without sending anything. Useful to watch
the vision layer work on a new map without moving your character.

---

## Calibration

The bot calibrates itself on **Start**: the UI scales with the window width (1920x1080 is 1.41x of 1366x768), so the measured 1366 geometry in the config is scaled to the live client and the gauges are re-detected if they moved.

* the HP/MP/EXP gauges are located by their red+blue bar pair (and re-detected
  after a window resize);
* the minimap panel is located by its light frame border, then verified by finding
  your yellow dot;
* both results are written back to `config\tutorial.ini`.

You only need the tool for the optional bits (button templates, monster sprites)
or when auto-detection fails (unusual UI skin, minimap moved off the top-left).

Press **Calibrate** in the bot window â€” or run `run_calibrate.cmd` â€” and follow the
tooltip. The bot pauses while the tool is open and resumes when you close it.

| Hotkey | Action |
|---|---|
| `Ctrl+Alt+3` | auto-detect the HP/MP/EXP gauges and save them |
| `Ctrl+Alt+8` | auto-detect the minimap panel and save it |
| `Ctrl+Alt+4` then `Ctrl+Alt+5` | mark the minimap corners manually (fallback) |
| `Ctrl+Alt+2` | save a 160x48 template around the cursor (button) |
| `Ctrl+Alt+6` | save a 24x24 template around the cursor (icon) |
| `Ctrl+Alt+7` | save a monster sprite (64x64) and register its 16x16 centre patch in `[Vision] MobTemplates` |
| `Ctrl+Alt+9` | save the **player core** (hover your character) - gives the bot your real screen position |
| `Ctrl+Alt+1` | full client screenshot into `%LOCALAPPDATA%\MSHack\captures\` |
| `Ctrl+Alt+0` | print current gauge/minimap readings to the log |
| `Ctrl+Alt+Q` | quit |

The bot also auto-detects the gauges at startup (and after a resize) if the
configured numbers do not match the screen.

### Optional dialog / revive buttons

Some NPC dialogs and the death screen only react to a mouse click. Capture the
button with `Ctrl+Alt+2`, name it `ui_ok` (or `ui_revive`), and the bot clicks it
whenever that graphic appears. Without the template, the bot relies on `SPACE`.

---

## Self-test

`run_selftest.cmd` writes a report to `logs\` without sending input:

```
SELFTEST client: 1366x768 @ 293,316
SELFTEST verify HUD: True
SELFTEST minimap cfg: 6,70 236x68  marker=True
SELFTEST gauges: HP 504..606  MP 612..714  EXP 725..827  y=760
SELFTEST #1  HP 100%  MP 100%  EXP 58%  player 51,46  mobs 3 : (30,35) (159,41) (194,51)
SELFTEST player blob: 668,516
SELFTEST screen monster hits: 0
```

Coordinates for the player and the dots are **minimap-local** (0,0 = the top-left
of the map picture).

If `marker=False`, Start re-detects the minimap panel automatically (the yellow
dot is the anchor); if that fails too, mark it with the calibration tool. If
`mobs 0` while red dots are visible, the rect is wrong. If `HP -`, re-detect the
gauges with the calibration tool. Each run also saves
`captures\frame-selftest.png`, which `tools\ProbeVision.au3` can test offline.

---

## Troubleshooting

**Nothing happens / character stands still**
The game must be the active window; the bot re-activates it every 2 s. If the UAC
prompt was declined, the process is not elevated and the game ignores its input.
Also check `logs\` â€” it records `WARN: game window is not focused`.

**`HP -` and no EXP tracking**
Gauges not found. Run the calibration tool, `Ctrl+Alt+3`. If the client is at the
login screen or in the cash shop, the HUD is absent by design.

**It walks past mobs / picks wrong targets**
Minimap rectangle is wrong (calibrate `Ctrl+Alt+4/5`) or `Step` is too big for the
map. Try `Step=2`.

**It keeps clicking the same spot / attacking air**
A red dot in the map artwork slipped through, or the mob is on another platform.
The stuck recovery handles most cases; lower `EngagePixels` if it swings too early.

**The log shows `look: 20+ creature(s)` and the bot runs in circles**
The camera was moving between the two frames. The sensor now checks for that and
abandons the look, so this should only remain if the client animates its background
(waterfalls, clouds). If it still happens, the sensor's second frame is too far from
the first; report it with `ProbeVision.au3 <frameA> <frameB>` output.

**It climbs a rope and hangs there**
Fixed: the stuck handler used to tap Up (grab) and then hold a direction and jump,
which released the rope again — the character bounced on it. It now watches the
minimap dot after the Up tap: if the dot rises it is on a rope and climbs to the top
(`stuck: grabbed a rope - climbing`). The climb also requires two stalled height
reads before stopping, so a quantised minimap sample no longer leaves it mid-rope.

**It walks into a wall toward a monster**
The minimap row tolerance was 6 px; on this wide map one minimap pixel is metres, so
6 px is a different platform. It is now 3 px for "same row" (4 px for a lone target),
and on-screen targets are limited to ±65 px vertically. Patrol also reverses at a
wall the stuck handler has already found.

**It walked into a portal and changed maps**
The safe-spot climb used to press Up blindly along the platform, which enters portals
too. Up is now only pressed within 14 px of a detected rope strand. If an accidental
change happens anyway, the bot remembers the arrival spot and walks back after
healing (`map: changed (portal) - return point …` → `act=return-map`), so it does not
keep hunting on the wrong map.

**It runs to the map edge and stays there**
Three things combined: the flee direction ran straight away from the nearest dot even
into the edge, at the edge the camera clamps (so the player is off-centre), and the
screen-position estimator fell back to the centre — which made every target look
300 px to the right. Now:

* flee and patrol reverse when there is less than 12 map px of room;
* the last good hair/core position is reused for 2.5 s instead of jumping to centre;
* with only a centre guess, on-screen targets are limited to 120 px and travel is
  left to the minimap dot;
* the motion sensor does not run at all without a real player position (otherwise
  the character's own sprite, outside the skip box, becomes a "creature").

**Scan says the player core was not saved**
`scan: no blue character under that name tag` means the OCR picked a word that is
not above the character (quest-panel text is the usual culprit — that is how a core
was once captured from the UI and locked the bot onto it). Nothing is saved and the
hair tracker is used. Re-run Scan with the character clearly visible, or hover it and
press `Ctrl+Alt+9`. A core that matches in the top UI strip is rejected at runtime
too.

**The rope search walked the wrong way / never grabbed**
Two causes, both fixed: the strand hint was the *strongest* on screen (this map has
several, so it jumped between them), and the direction was computed from the player
position, which could be a decoy 500 px away. Now the hint is the strand **nearest**
to the character, the hair search is limited to ±220 px around the last known
position (with a full-band retry when a climb/drop moves it further), and the grab
nudges onto the strand and lets the character stop before pressing Up.

**It runs along the same ledge instead of jumping to the empty platform**
Flee steps are now **running jumps** (`FleeStep`): hold the direction, press jump,
keep moving. If the character still never leaves the ground, the jump key is wrong
for this client — `[Keys] Jump={SPACE}` ships, classic MapleStory uses `{ALT}`; set it
to whichever key actually jumps.

**The character dies / HP never recovers**
There is nothing to recover with: set `[Keys] Potion` to a quickslot key that holds
red potions (`Potion=1`), and make sure `HealSkill` is a real heal key. The log prints
`WARN: no potion key is set` when a safe spot is entered without one. At critical HP
the bot does look for a rope/ladder and climb it (see the safe spot section), but
that is an escape, not healing.

**`mobs 0` while monsters are clearly on screen**
First check the minimap picture: if the yellow dot is outside the `[Minimap]` rect,
Start's auto-detect normally fixes it; otherwise mark it with `Ctrl+Alt+8`. A
monster standing on top of the player is hidden by the yellow dot, so `mobs` can
read 0 while one is right next to you — the bot then hunts by contact damage (it
swings at the side it is hit from) until the dots separate.

**Multiple monitors**
Coordinates are absolute and DPI-aware; run the client on the primary monitor and
run the calibration tool if you move it.

---

## Layout

```
mshacks\
  run_bot.cmd            start the bot
  stop_bot.cmd           kill the bot / AutoIt host
  run_calibrate.cmd      live calibration overlay
  run_selftest.cmd       vision report, no input
  build.cmd              compile src\TutorialBot.au3 + tools\Calibrate.au3 -> dist\
  config\tutorial.ini    all tunables
  src\MSLib.au3          window, capture, pixel, minimap, gauge, input helpers
  src\TutorialBot.au3    the bot
  tools\Calibrate.au3    calibration overlay
  tools\SelfTest.au3     vision report (saves frame-selftest.png)
  tools\ProbeVision.au3  offline template/probe test against a client frame
  lib\                   ImageSearch UDF + x86/x64 DLL (screen search, SIMD)
  templates\             button + monster templates
  dist\                  compiled exe (hidden from the VS Code explorer)
```

Runtime data is **outside** the workspace, so the editor's file watcher never
sees it:

```
%LOCALAPPDATA%\MSHack\
  logs\                  per-run logs
  captures\              screenshots (auto-purged after 7 days)
  maps\<id>\             downloaded map json + parsed graph
  sprites\<mobid>\       downloaded monster sprite frames
```

`dist\`, `*.exe` and `*.dll` are excluded from the VS Code explorer/watcher via
`.vscode\settings.json` â€” clicking a multi-MB binary in the explorer can hang it.

Rebuild after editing:

```bat
build.cmd
```

---

## Notes

* The bot only reads screen pixels and sends `SendInput` key events, exactly like a
  human at the keyboard. The game process is never opened.
* The optional tooltip HUD is drawn **beside** the game window on purpose â€” a tooltip
  over the client would be captured by the pixel scanner. The GUI window is moved off
  the client automatically when you press Start.
* Movement keys are released on pause/stop and when the game loses focus.
* Maple Island has no maps that need special handling; the same loop works on
  Mushroom Town, A Split Road, and the other level 1â€“10 maps.
