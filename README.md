# Midnight Loading Screen

Custom FiveM loadscreen with live server stats, background slideshow, music player, and staff panel.
---

## Discord
https://discord.gg/8YpYsafebn
---

## Showcase
https://www.youtube.com/watch?v=rdxRVXlv1TY
---

## DEPENDENCIES
midnight_bridge 
- https://github.com/midnightchronicles/midnight_bridge
---

## Installation

1. Copy the `midnight_loadingscreen` folder into your server `resources` directory.
2. Add to `server.cfg`:

```cfg
ensure midnight_bridge # Required for live job/staff stats (start before the loadscreen)

ensure midnight_loadingscreen

# Optional — hides the default FiveM busy spinner on the loadscreen
setr sv_showBusySpinnerOnLoadingScreen false
```

3. Restart the server.

---

## Configuration

| File | What to edit |
|------|----------------|
| **`config.lua`** | Layout design + all colours / theme |
| **`web/config.js`** | Server name, images, music, staff, owners |

---

## Version checker

On server start, the resource automatically compares your installed version (`version` in `fxmanifest.lua`) against the latest [GitHub release](https://github.com/midnightchronicles/midnight_loadingscreen/releases). No config needed.

---

## Design & theme — `config.lua`

Edit **`config.lua`** at the resource root to change the layout and rebrand the entire loadscreen. No CSS knowledge needed.

```lua
Config.Design = 'default' -- 'default' | 'sidebar' | 'cinematic' | 'focus' | 'dispatch'
```

| Design      | Look |
|-------------|------|
| `default`   | Floating panels: stats top, staff left, music right, progress bottom |
| `sidebar`   | One solid full-height column on the left, scenery on the right |
| `cinematic` | Letterbox bars: stats + music on top, title + giant percent on the bottom |
| `focus`     | Giant centred server name, staff + music cards in the bottom corners |
| `dispatch`  | Police MDT terminal: monospace, square edges, segmented progress bar |

Every design uses the same music, staff, rules, updates and `Config.Theme`. `*_rgb` values are worked out from the matching hex colour, so you only need to set the hex. To tweak one design without affecting the others, add overrides under `Config.Theme.designs`:

```lua
designs = {
    dispatch = { accent = '#7fd18b' },
},
```

The server validates the design name and every theme value once on start; unknown designs fall back to `default` and invalid values are skipped with a console warning. Only the selected design's stylesheet is loaded by the client.

Restart the resource after changing the design or colours (`ensure midnight_loadingscreen`).

---

## Loading to character selection

The loadscreen runs this sequence itself:

1. Stay up while resources load. If that wait runs long, "Still working on it" appears.
2. When loading finishes, show the welcome and fade the loadscreen out.
3. Keep the loadscreen NUI mounted during the welcome. Character selection opens as soon as that NUI is closed.
4. Hold the welcome for 3 seconds.
5. Close the loadscreen so character selection can start, and keep the welcome covering the screen while the selector loads.
6. Hide the welcome, including its background, as soon as character selection is ready.

`Handoff()` does not close anything. Character selection calls it when the selector is ready, and the welcome stays up until that moment so the world is not shown in between.

In `17mov_CharacterSystem/client/functions.lua`:

```lua
function ShutDownLoadingScreen()
    if GetResourceState('midnight_loadingscreen') == 'started' then
        exports['midnight_loadingscreen']:Handoff()
        return
    end

    ShutdownLoadingScreen()
    ShutdownLoadingScreenNui()
end
```

---

## Quick config — `web/config.js`

Everything except colours is in **`web/config.js`**.

### Server name

```js
serverName: "YourServerName",
```

### Background images

Any public image URL or local file (if added to `fxmanifest.lua` `files`). URLs containing `CHANGE-ME` or `placeholder` are ignored; if every image fails, a solid fallback background is used instead.

```js
backgroundImages: [
  "https://your-cdn.com/image1.png",
  "https://your-cdn.com/image2.webp",
],
```

To use local images: place in `web/images/`, add `'web/images/*.png'` to `fxmanifest.lua`, then use `"images/yourfile.png"`.

## Music tracks

Audio must be **local files** in `web/sound/` (not external URLs).

### Step 1 — Add files

Put up to **2** tracks in `web/sound/`:

```
web/sound/track1.mp3
web/sound/track2.mp3
```

For video with sound, use `.mp4` and set `sound: "mp4"` in config. MP4 is untested — use at your own risk.

### Step 2 — Edit `web/config.js`

```js
sound: "mp3",   // "mp3" = audio only  |  "mp4" = video with sound
tracks: [
  { file: "track1.mp3", title: "Artist - Song Name" },
  { file: "track2.mp3", title: "Artist - Song Name" },
],
```

| Field   | Description                                              |
|---------|----------------------------------------------------------|
| `file`  | Filename only (e.g. `track1.mp3`) — do not include `sound/` |
| `title` | Label shown in the music player                          |

---

## Live stats bar (top)

Requires **midnight_bridge** and your framework (e.g. QBX) running.

| Stat                    | Source                                              |
|-------------------------|-----------------------------------------------------|
| Online                  | Players fully loaded in the server                  |
| Police / EMS / Mechanic   | Job counts (`police`, `ambulance`, `mechanic`)      |
| Staff                   | Players with framework admin                        |
| Connecting              | Players still loading in (not fully in server yet)  |

Job names are set in `server/server.lua` if your server uses different names:

```lua
local JOB_POLICE = 'police'
local JOB_EMS = 'ambulance'
local JOB_MECHANIC = 'mechanic'
```

---

## Other tweaks

| What                               | File                 | Notes                                                                 |
|------------------------------------|----------------------|-----------------------------------------------------------------------|
| Loadscreen handoff | character selection client script | The loadscreen shows the welcome first and closes its NUI only after the welcome is gone. Character selection opens when that NUI closes. `Handoff()` only marks readiness. Do not call `ShutdownLoadingScreenNui()` from character selection. |
| Slow-load notice | `web/config.js` | `slowLoadDelay: 20000` — waits 20 seconds at 100% before "Still working on it" appears. It also appears sooner if resources are still loading. |
| Advanced layout tweaks              | `web/style.css`     | Only needed for structural changes; colours are in `config.lua` |

---

## Troubleshooting

- **Stats show 0 or stay on "..."** — Live counts need `midnight_bridge` and a server restart. Job counts appear after the first stats payload.
- **Music not playing** — Confirm files exist in `web/sound/`, names match `config.js`, and restart the resource.
- **Images not loading** — Broken URLs fall back to letter avatars (staff) or a solid background (slideshow). Replace `CHANGE-ME` URLs in `config.js`.
- **Job counts wrong** — Update job name constants in `server/server.lua` to match your framework jobs.
- **Loadscreen never closes** — The loadscreen closes itself after the welcome. Character selection should call `Handoff()` and must not call `ShutdownLoadingScreenNui()`.
- **World shows before character selection** — The welcome was hidden before the selector finished opening. The welcome now stays up until character selection is ready.
- **Loading screen flickers or welcome stays behind the selector** — The loadscreen NUI was closed before the welcome finished, so character selection opened underneath it.

---

## Credits

- Midnight Chronicles loading screen
- midnight_bridge integration for live server stats
