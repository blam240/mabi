# Reading game memory (64-bit client)

The pixel bot is limited by what it can see. Memory would give exact world
coordinates for the player and every monster. This is the start of that path.

**Risk, stated once:** the client is a Steam `MapleStory Classic` build with
anti-cheat modules (`MapleSecurePC64.dll`, `nmconew64.dll`, `NexonAnalytics64.dll`).
External reads are not guaranteed to be invisible. Use it on an account you can
afford to lose. The bot's input side does not change — it still sends SendInput.

## Why a helper is needed

`AutoIt3.exe` is 32-bit. A 32-bit process can *open* a 64-bit process, but it
cannot represent 64-bit pointers, so pointer chains are impossible. `tools\MemoryProbe.exe`
is a small x64 C# tool (source: `tools\MemoryProbe.cs`, compiled with
`C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe /platform:x64`).
The bot stays x86; it will read a small text file the helper writes.

## Commands

`mem_probe.cmd` self-elevates (the game runs elevated, so a normal shell gets
`OpenProcess failed: 5`).

```
mem_probe.cmd modules MapleStory.exe
mem_probe.cmd scan  MapleStory.exe int 122          first scan, writes %LOCALAPPDATA%\MSHack\mem\candidates.txt
mem_probe.cmd next  MapleStory.exe int 130          keep only addresses that now hold 130
mem_probe.cmd read  MapleStory.exe base+1A2B3C,10,20
mem_probe.cmd watch MapleStory.exe base+1A2B3C,10,20 "%LOCALAPPDATA%\MSHack\mem\player.txt" 200
```

Scripted variants (one UAC prompt, output appended to `mem\probe.log`):

```
mem_run.cmd scanpair MapleStory.exe 130 65 200    int 130 with 65 within 0x200 bytes
mem_run.cmd scanstr  MapleStory.exe Pilgamesh     ASCII + UTF-16 occurrences
mem_run.cmd dump     MapleStory.exe D39F92C0 800  annotated int32/float window
mem_run.cmd follow   MapleStory.exe D39F92C0 400  pointers stored in the struct
mem_run.cmd ptrs     MapleStory.exe D39F92C0 3    reverse pointer scan -> module static
mem_run.cmd diff     MapleStory.exe D39F92C0 800 2000   changed dwords while walking
mem_run.cmd watchints MapleStory.exe D39F92C0 16 mem\player.txt 100
mem_batch.cmd <file>                              one command per line, one UAC
```

`diff` is how X/Y are identified: dump, walk the character for the given
milliseconds, dump again; every dword whose value moved by a sane delta is printed
(`+OFF old -> new delta=`). `watchints` writes N consecutive int32s to a file every
N ms; the bot reads that file for exact world coordinates.

`base` is the main module base; `GameAssembly.dll+...` style names also work.
`scan` covers committed, readable, private regions (skips code and mapped files) and
keeps up to 300k candidates. `next` re-reads them, so a value that changes while you
play narrows the list fast.

## Finding the player (Cheat Engine is faster for this)

1. In Cheat Engine 7.x (x64 build), attach to **MapleStory.exe**.
2. Scan type **4 Bytes**, `Unknown initial value`.
3. Walk right for a second → **Increased value**; walk left → **Decreased value**.
   Repeat until ~50 addresses remain (a couple of dozen is typical).
4. Look for a pair of adjacent addresses where one is X and the next 4 bytes is Y
   (both change when you jump/walk). MapleStory keeps them as ints, Y growing
   downward.
5. Right-click the X address → **Find out what accesses this address** → walk once,
   take the instruction → **Show in disassembler** → walk the pointer chain back to a
   module-relative base. Record: `module+offset` and the list of struct offsets.
6. Verify with `mem_probe.cmd read MapleStory.exe base+...,off,off` while walking.

## Finding the monsters (the real prize)

With the player struct found, the same object usually references the map:

1. In CE, right-click the player object → **Browse this memory region**; look for
   pointers that lead to an array of similar structures (mobs have a type/id and
   x/y pair too).
2. A faster route: scan for a monster's **HP** (4 bytes) while hitting it, the way
   the player's HP is found. Mob HP sits next to its position in the mob object.
3. When you have a candidate mob object, note the pointer to the mob *array* and its
   count; those are the two values the helper needs.

Once the chains are known, a `watch` call can write `playerX playerY` (and later a
mob list) to `%LOCALAPPDATA%\MSHack\mem\player.txt`; the bot can read that file at
the top of `BotTick` and replace the pixel position (and eventually the minimap
dots) with exact values.

## Current state

**Player position is found and wired into the bot.** The client maps a second copy of
its image at a low base (`MapleStory.exe` itself sits at `0x140000000`, but the
movement data is around `0x10000+`). Two adjacent int32 at absolute **`0x1594D8`**
are world X and Y (Y grows downward). They survive restarts of the client; verify
with `dump MapleStory.exe 1594D8 10` while walking.

```
bgwatch MapleStory.exe 1594D8 2 %LOCALAPPDATA%\MSHack\mem\player.txt 100
```

writes `x y` every 100 ms; the bot reads it (`MemReadPlayer`, `MemActive`) and uses it
for the exact fall guard and the world-position model. `player.txt` must be fresh
(< 5 s); restart the watcher after rebuilding `MemoryProbe.exe` (the build fails while
a watcher holds the exe - `kill MemoryProbe` first).

### SendInput, not keybd_event

This client ignores `keybd_event` but accepts `SendInput`. `CmdWalkKey` uses
`SendInput` with a scan code (`MapVirtualKey`); verify by walking and dumping
`1594D8` before/after.

### Capturing the client - three traps

1. **BitBlt of the window DC goes stale.** `GetDC(hwnd)+BitBlt` returns the last
   frame drawn while the window was active; it can be minutes old. Use a screen
   grab, or `shotfull` (`PrintWindow` with `PW_CLIENTONLY|PW_RENDERFULLCONTENT`).
2. **The HUD only exists while the window is active.** The client stops drawing the
   HP/MP/EXP bars (and the chat bar) when it loses focus, so an inactive capture
   shows a bare playfield. The bot captures from the *screen*, so it must hold the
   focus it takes at Start.
3. **The window restores its old position when it is activated.** `SetWindowPos`
   to `0,0` is undone by the next focus change, so move it *after* focusing
   (`raisewin` then `movewin 0 0`) and do not re-activate it.

### Geometry on this machine (125 % scaling, 2560x1440 + 2560x1440)

The client reports `1536x864` to DPI-unaware tools but is **1920x1080 physical**
(`GetDpiForWindow` = 120). AutoIt is DPI-aware, so the bot sees 1920x1080 and the
1920 HUD numbers below apply with no scaling:

- gauges: HP 707..853, MP 859..1005, EXP 1011..1190, bar row y=1060
- minimap map picture: `6,73 210x137` **baseline** (Start scales x1.405 -> live
  `8,102 295x192`; the whole picture, not a strip)
- `rect` prints window/client geometry; `movewin <x> <y>` moves it.

### The body struct behind the position

`0x1594D8` is inside a physics/engine body:

```
0x1594C8 +00  qword (id/flags)      0x1594D8 +10  int  worldX
0x1594C8 +08  ptr  (heap string)    0x1594DC +14  int  worldY
0x1594C8 +28  qword 0x140000000 (main module base)
```

Two globals point at it: `0x158EA0` and `0x11894B8` (both hold `0x1594C8`).
`refsall` finds only these two, so the bodies are **not** in a pointer array; the
region around `0x1594C8` also holds foothold polylines (e.g. `(180,335),(335,347)`),
not actors. The player *game object* (name, stats, map pointer) has not been located
yet:

- `scanstr Pilgamesh` -> 59 ASCII copies, all chat/UI buffers (no UTF-16 copy);
- `scanquad 130 65` -> 0 (stats are not `[hp][hp][mp][mp]` int32);
- `scan int 164622` (template file name) -> 0 (file name is not the mob id).

### Probe commands added for the mob hunt

```
scanpairrange <xmin> <xmax> <ymin> <ymax> <file>   adjacent int pairs in every region
snapvals <vmin> <vmax> <addrminHex> <addrmaxHex> <file>   private-heap int snapshot
cmpvals <fileA> <fileB> <dmin> <dmax>             changed values between snapshots
click <clientX> <clientY>                         real SendInput click (DPI-correct)
```

`snapvals 1 300 70000000 F0000000 vA.txt` then `cmpvals vA vB -100 -1` is the
Cheat-Engine "decreased value" scan: 3.4 M values per snapshot, ~1.8 k change per
1.2 s, and `cmpvals` also lists values that vanished (`GONE`). A mob HP shows up as a
small step down and then a disappearance when it dies; intersect two rounds and drop
the regular timer-like deltas (e.g. 129->105->81, a fixed -24 per frame).

### DPI awareness and real clicks

`MemoryProbe.exe` now calls `SetProcessDpiAwareness(2)` at startup. Before that it was
DPI-virtualized (saw the client as 1536x864 and `SetCursorPos` aimed at 0.8x the
target). Now `rect` reports the same 1920x1080 @ 9,38 that the bot uses.

`click` does `SetCursorPos` + `SendInput` mouse down/up in physical client pixels.
Verified twice: it pressed the real **REVIVE IN TOWN** button and brought a dead
character back (Southperry, 130/130). Posted `WM_LBUTTONDOWN` (`clickwin`) does not
reliably drive this client's dialogs.

The revive button is at client **950,593** in the 1920x1080 client = **49.5 %, 54.9 %**
(near the centre). Config now `ReviveX=49`, `ReviveY=55`; the old 88/75 values were a
misidentified orange blob (the cash-shop buttons).

### Map exits are touchy

Southperry -> A Split Road is the left-edge portal: walk to the wall (x about -632)
and press Up. It triggers only intermittently (a touch portal seems to have a
cooldown / exact-pixel requirement), so the character can get stuck in town; the ship
on the right is the Victoria Island route, not the hunting fields.


## Open task: the mob list

The motion sensor plus the minimap dots still do the targeting. Next anchors to try:
mob **HP** (hit one and scan for a value that steps down), the 16-bit stat layout
(`scanhex`), or the map's entity vector reached from the player game object once its
name/stats are found. A mob's y equals the platform row (same as the player's y), so
a pair scan with `y == playerY` and a narrow x window around a visible mob is the
tightest filter.


