# Dotfiles

Editor configuration, personal agent instructions and skills, and a macOS-only SketchyBar setup.

## Link the configuration

From this checkout:

```sh
bash ./symlinks.sh
```

On Windows, run the PowerShell installer instead:

```powershell
powershell.exe -ExecutionPolicy Bypass -File .\symlinks.ps1
```

The installers work from any checkout location. They select the Zed config path
for the host OS and link Neovim, IdeaVim, and the existing agent skills. Existing
configs and conflicting symlinks are preserved as `.backup`, `.backup.1`, etc.;
rerunning them leaves correct links alone.

**Only macOS (`Darwin`) links `macos/sketchybar/` to `~/.config/sketchybar`.**
Linux and Windows do not install, link, or configure any macOS desktop apps.
The installers only create links; they do not install software, start services,
or change application preferences. Windows requires permission to create
symlinks (Developer Mode or an elevated PowerShell session).

## Personal agent instructions

Run the installer for your OS once per machine. It links
[agents/AGENTS.md](agents/AGENTS.md) to `~/AGENTS.md` and [skills/](skills/)
to `~/.agents/skills`. Pi reads the shared engineering principles for projects
under your home directory. Keep instructions specific to a machine or workplace
in separate files such as `~/.pi/agent/AGENTS.md` or a project’s own `AGENTS.md`.

Edit the shared file in this repo, commit and push, then pull on your other
machines. The links keep working after a pull. Run `/reload` in an existing Pi
session or start a new one to pick up changes.

## macOS: SketchyBar + FlashSpace

The full-width bar uses a Kanagawa wave-inspired palette, with a layout inspired
by [Frank Carvajal's setup](https://frankcarv.com/blog/sketchy).

- Left: separated, bordered FlashSpace workspace buttons (cream when active).
- Right: Spotify song/artist while playing, weather in Celsius, volume, battery
  percentage, and date/time. Click the date to open Calendar.
- Rectangle adds no gaps between snapped windows or screen edges. The bar's
  40-point top area remains reserved so windows don't sit underneath it.
- Workspace/window shortcuts remain owned by FlashSpace and Rectangle. No new
  global keybindings or mouse controls are installed.

### Prerequisites

Install SketchyBar, FlashSpace, Rectangle, and Hack Nerd Font on the Mac. Spotify
is optional. For example, using Homebrew:

```sh
brew tap FelixKratz/formulae
brew install sketchybar
brew install --cask flashspace rectangle font-hack-nerd-font
# Optional:
brew install --cask spotify
```

Then run `bash ./symlinks.sh`. Start the bar with `brew services start sketchybar`,
or use `sketchybar --reload` if it is already running.

### FlashSpace hooks

Enable **Integrations** in FlashSpace and set these commands:

**Run script on workspace change:**

```sh
sketchybar --trigger flashspace_workspace_change WORKSPACE="$WORKSPACE" DISPLAY="$DISPLAY"
```

**Run script on profile change:**

```sh
sketchybar --reload
```

Set up workspace names, apps, displays, and keyboard shortcuts in FlashSpace.
Profiles are intentionally not copied into this repo: display assignments and
app choices are machine-specific. The bar reads the active profile at startup
and reloads when the profile changes.

### Rectangle gaps

Rectangle's gap size is 0, so snapped windows have no added spacing between
one another or the screen edges. Reserve the bar's full 40-point height so
windows don't sit underneath it. With the menu bar hidden, external displays
need a 40-point top reservation. This MacBook already reserves 32 points for
its notch, so it needs 8 additional points:

```sh
defaults write com.knollsoft.Rectangle gapSize -float 0
defaults write com.knollsoft.Rectangle applyGapsToMaximize -int 1
defaults write com.knollsoft.Rectangle skipGapTopEdge -bool false
defaults write com.knollsoft.Rectangle screenEdgeGapTop -int 40
defaults write com.knollsoft.Rectangle screenEdgeGapTopNotch -int 8
defaults write com.knollsoft.Rectangle screenEdgeGapLeft -int 0
defaults write com.knollsoft.Rectangle screenEdgeGapRight -int 0
defaults write com.knollsoft.Rectangle screenEdgeGapBottom -int 0
```

The notch-specific value replaces the regular top reservation on notched
displays. These are logical points, not physical Retina pixels. If the bar
changes, use `max(0, bar bottom - macOS reserved top inset)` for each display
type; the inset is `NSScreen.frame.maxY - NSScreen.visibleFrame.maxY`.

Quit and reopen Rectangle, then re-snap existing windows. These gaps apply to
Rectangle layouts, not manual dragging or native macOS fullscreen.

### Permissions and Spotify

Grant FlashSpace and Rectangle their requested Accessibility permissions.
Allow SketchyBar to control Spotify when macOS asks; the widget only reads the
playing track and does not change playback. It hides when paused, stopped, or
closed. Spotify notifications update it on track changes, with a 10-second
fallback refresh. It uses the desktop app, not Spotify's web player.

### Weather

Weather uses [wttr.in](https://wttr.in/) without an API key and refreshes every
30 minutes and on wake. It is set to Aarhus, Denmark; requests disclose your IP
address to the service. To choose another city, edit the URL in
`macos/sketchybar/plugins/weather.sh` (encode spaces as `%20`), then reload the
bar. If the service is unavailable, the widget shows `Weather --°C`.

### Editing

`~/.config/sketchybar` is a symlink into this repo. Edit the tracked files, then:

```sh
sketchybar --reload
```

Colours live in `macos/sketchybar/colors.sh`; the layout is in `sketchybarrc`, and
widget scripts are in `plugins/`. Never commit local backup directories,
application preferences, or permission databases.

## Checks

These tests use temporary homes and mocked app commands; they do not alter your
real configuration, window layout, audio, or Spotify playback.

```sh
bash tests/symlinks.sh
bash macos/sketchybar/tests/flashspace.sh
bash macos/sketchybar/tests/layout.sh
bash macos/sketchybar/tests/widgets.sh
```

The installer checks simulate macOS, Linux, and Windows platform names. Native
Windows symlink privileges and macOS GUI permissions still need checking on the
corresponding machine.
