{ lib, ... }:

let
  inherit (lib) mkOption types;

  bindType = types.submodule (
    { config, ... }:
    {
      options = {
        enable = mkOption {
          type = types.bool;
          default = true;
        };
        key = mkOption {
          type = types.str;
          description = ''Modifiers and an exact xkb keysym name (e.g. space, BackSpace) joined by "+", e.g. "Mod+Shift+Return". Mod is Super.'';
        };
        spawn = mkOption {
          type = types.nullOr (types.listOf types.str);
          default = null;
          description = "Command to run, on every desktop.";
        };
        shell = mkOption {
          type = types.nullOr (types.listOf types.str);
          default = null;
          description = "serpantinum subcommand, on the desktops serpantinum runs on (Hyprland, niri).";
        };
        hyprland = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Hyprland Lua dispatcher, e.g. \"hl.dsp.window.close()\". Wins over spawn/shell.";
        };
        niri = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "niri action, e.g. \"close-window\". Wins over spawn/shell.";
        };
        gnome = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "GNOME dconf keybinding as <schema path>/<key>. Wins over spawn.";
        };
        repeat = mkOption {
          type = types.bool;
          default = false;
        };
        locked = mkOption {
          type = types.bool;
          default = false;
          description = "Also fire while the session is locked.";
        };
        command = mkOption {
          type = types.nullOr (types.listOf types.str);
          readOnly = true;
          default = if config.shell != null then [ "serpantinum" ] ++ config.shell else config.spawn;
        };
      };
    }
  );

  shell = cmd: { shell = lib.splitString " " cmd; };
  wm = "org/gnome/desktop/wm/keybindings";
  mediaKeys = "org/gnome/settings-daemon/plugins/media-keys";
  gnomeShell = "org/gnome/shell/keybindings";

  workspaceBinds = lib.listToAttrs (
    lib.concatMap (
      i:
      let
        n = toString i;
        key = toString (lib.mod i 10);
      in
      [
        (lib.nameValuePair "workspace-${n}" {
          key = "Mod+${key}";
          hyprland = "hl.dsp.focus({ workspace = ${n} })";
          niri = "focus-workspace ${n}";
          gnome = "${wm}/switch-to-workspace-${n}";
        })
        (lib.nameValuePair "move-to-workspace-${n}" {
          key = "Mod+Shift+${key}";
          hyprland = "hl.dsp.window.move({ workspace = ${n} })";
          niri = "move-window-to-workspace ${n}";
          gnome = "${wm}/move-to-workspace-${n}";
        })
      ]
    ) (lib.range 1 10)
  );

  defaults = workspaceBinds // {
    terminal = { key = "Mod+Return"; spawn = [ "kitty" ]; };
    browser = { key = "Mod+F"; spawn = [ "firefox" ]; };
    files = { key = "Mod+E"; spawn = [ "ski" ]; gnome = "${mediaKeys}/home"; };

    close = { key = "Mod+Q"; hyprland = "hl.dsp.window.close()"; niri = "close-window"; gnome = "${wm}/close"; };
    maximize = {
      key = "Mod+Alt+F";
      hyprland = ''hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })'';
      niri = "maximize-window-to-edges";
      gnome = "${wm}/toggle-maximized";
    };
    float = { key = "Mod+Shift+F"; hyprland = ''hl.dsp.window.float({ action = "toggle" })''; niri = "toggle-window-floating"; };
    overview = { key = "Mod+BackSpace"; niri = "toggle-overview"; gnome = "${gnomeShell}/toggle-overview"; };

    drag = { key = "Mod+mouse:272"; hyprland = "hl.dsp.window.drag()"; };
    drag-resize = { key = "Mod+mouse:273"; hyprland = "hl.dsp.window.resize()"; };

    focus-left = { key = "Mod+Left"; hyprland = ''hl.dsp.focus({ direction = "left" })''; niri = "focus-column-left"; };
    focus-right = { key = "Mod+Right"; hyprland = ''hl.dsp.focus({ direction = "right" })''; niri = "focus-column-right"; };
    focus-up = { key = "Mod+Up"; hyprland = ''hl.dsp.focus({ direction = "up" })''; niri = "focus-window-or-workspace-up"; };
    focus-down = { key = "Mod+Down"; hyprland = ''hl.dsp.focus({ direction = "down" })''; niri = "focus-window-or-workspace-down"; };

    move-left = { key = "Mod+Ctrl+Left"; hyprland = ''hl.dsp.window.move({ direction = "l" })''; niri = "move-column-left"; };
    move-right = { key = "Mod+Ctrl+Right"; hyprland = ''hl.dsp.window.move({ direction = "r" })''; niri = "move-column-right"; };
    move-up = { key = "Mod+Ctrl+Up"; hyprland = ''hl.dsp.window.move({ direction = "u" })''; niri = "move-column-to-workspace-up"; };
    move-down = { key = "Mod+Ctrl+Down"; hyprland = ''hl.dsp.window.move({ direction = "d" })''; niri = "move-column-to-workspace-down"; };

    shrink-width = { key = "Mod+Shift+Left"; repeat = true; hyprland = "hl.dsp.window.resize({ x = -50, y = 0, relative = true })"; niri = ''set-column-width "-5%"''; };
    grow-width = { key = "Mod+Shift+Right"; repeat = true; hyprland = "hl.dsp.window.resize({ x = 50, y = 0, relative = true })"; niri = ''set-column-width "+5%"''; };
    shrink-height = { key = "Mod+Shift+Up"; repeat = true; hyprland = "hl.dsp.window.resize({ x = 0, y = -50, relative = true })"; niri = ''set-window-height "-5%"''; };
    grow-height = { key = "Mod+Shift+Down"; repeat = true; hyprland = "hl.dsp.window.resize({ x = 0, y = 50, relative = true })"; niri = ''set-window-height "+5%"''; };

    brightness-down = shell "brightness lower" // { key = "XF86MonBrightnessDown"; repeat = true; locked = true; gnome = "${mediaKeys}/screen-brightness-down"; };
    brightness-up = shell "brightness raise" // { key = "XF86MonBrightnessUp"; repeat = true; locked = true; gnome = "${mediaKeys}/screen-brightness-up"; };

    screenshot = shell "screenshot" // { key = "Print"; locked = true; gnome = "${gnomeShell}/show-screenshot-ui"; };
    screenshot-edit = shell "screenshot --edit" // { key = "Shift+Print"; locked = true; };
    screenshot-full = shell "screenshot --full" // { key = "Mod+Print"; locked = true; gnome = "${gnomeShell}/screenshot"; };
    screenshot-full-edit = shell "screenshot --full --edit" // { key = "Mod+Shift+Print"; locked = true; };

    lock = shell "lock" // { key = "Mod+L"; locked = true; gnome = "${mediaKeys}/screensaver"; };
    power = shell "lock" // { key = "XF86PowerOff"; locked = true; };

    play-pause = { key = "Mod+space"; spawn = [ "playerctl" "play-pause" ]; locked = true; gnome = "${mediaKeys}/play"; };
    media-play = { key = "XF86AudioPlay"; spawn = [ "playerctl" "play-pause" ]; locked = true; gnome = "${mediaKeys}/play"; };
    media-pause = { key = "XF86AudioPause"; spawn = [ "playerctl" "play-pause" ]; locked = true; gnome = "${mediaKeys}/pause"; };
    media-prev = { key = "XF86AudioPrev"; spawn = [ "playerctl" "previous" ]; locked = true; gnome = "${mediaKeys}/previous"; };
    media-next = { key = "XF86AudioNext"; spawn = [ "playerctl" "next" ]; locked = true; gnome = "${mediaKeys}/next"; };
    mic-mute = shell "volume mic-toggle" // { key = "XF86AudioMicMute"; locked = true; gnome = "${mediaKeys}/mic-mute"; };
    mute = shell "volume mute-toggle" // { key = "XF86AudioMute"; locked = true; gnome = "${mediaKeys}/volume-mute"; };
    volume-down = shell "volume lower" // { key = "XF86AudioLowerVolume"; repeat = true; locked = true; gnome = "${mediaKeys}/volume-down"; };
    volume-up = shell "volume raise" // { key = "XF86AudioRaiseVolume"; repeat = true; locked = true; gnome = "${mediaKeys}/volume-up"; };

    launcher = shell "msg toggle launcher" // { key = "Mod+D"; gnome = "${gnomeShell}/toggle-application-view"; };
    reload = shell "reload" // { key = "Mod+R"; };
    clipboard = shell "msg toggle clipboard" // { key = "Mod+C"; };
    music = shell "msg toggle music" // { key = "Mod+M"; };
    system = shell "msg toggle system" // { key = "Mod+B"; gnome = "${gnomeShell}/toggle-quick-settings"; };
    wallpaper = shell "msg toggle wallpaper" // { key = "Mod+W"; };
    calendar = shell "msg toggle calendar" // { key = "Mod+S"; gnome = "${gnomeShell}/toggle-message-tray"; };
    network = shell "msg toggle network" // { key = "Mod+N"; };
    volume = shell "msg toggle volume" // { key = "Mod+V"; };
    cheatsheet = shell "msg toggle settings" // { key = "Mod+H"; };
    bar-autohide = shell "msg bar autohide" // { key = "Mod+A"; };
  };
in
{
  options.my.keybinds = mkOption {
    type = types.attrsOf bindType;
    default = { };
    description = "Keybinds shared by every desktop (Hyprland, niri, GNOME). Each desktop renders the ones it has an action for.";
  };

  config.my.keybinds = lib.mapAttrs (_: lib.mapAttrs (_: lib.mkDefault)) defaults;
}
