{ lib, config, osConfig, pkgs, inputs, ... }:

let
  inherit (lib.generators) mkLuaInline toLua;

  hyprctl = "${osConfig.programs.hyprland.package}/bin/hyprctl";
  primary = lib.findFirst (m: m.primary) null config.my.monitors;

  modifiers = { Mod = "SUPER"; Super = "SUPER"; Ctrl = "CTRL"; Shift = "SHIFT"; Alt = "ALT"; };
  hyprKey =
    key:
    let
      parts = lib.splitString "+" key;
    in
    lib.concatStringsSep " + " (map (m: modifiers.${m}) (lib.init parts) ++ [ (lib.last parts) ]);

  mkBind =
    b:
    let
      action =
        if b.hyprland != null then b.hyprland
        else "hl.dsp.exec_cmd(${toLua { } (lib.escapeShellArgs b.command)})";
      flags =
        lib.optionalAttrs b.repeat { repeating = true; }
        // lib.optionalAttrs b.locked { locked = true; }
        // lib.optionalAttrs (lib.hasInfix "mouse:" b.key) { mouse = true; };
    in
    { _args = [ (hyprKey b.key) (mkLuaInline action) ] ++ lib.optional (flags != { }) flags; };

  binds = lib.filter (b: b.enable && (b.hyprland != null || b.command != null)) (lib.attrValues config.my.keybinds);

  startup =
    [ "hl.exec_cmd(${toLua { } "serpantinumd start"})" ]
    ++ lib.optional (primary != null) "hl.dispatch(hl.dsp.focus({ monitor = ${toLua { } primary.name} }))";
in
{
  imports = [ ./serpantinum.nix ];

  wayland.systemd.target = "hyprland-session.target";

  xdg.configFile."hypr/serpantinum".source = "${inputs.serpantinum}/compositors/hyprland/config";

  xdg.configFile."hypr/hyprland.lua".onChange = ''
    export XDG_RUNTIME_DIR=''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
    for i in $(${hyprctl} instances -j | ${lib.getExe pkgs.jq} -r '.[].instance'); do
      ${hyprctl} -i "$i" reload || true
    done
  '';

  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;
    configType = "lua";

    settings = {
      serpantinum_env._var = mkLuaInline ''require("serpantinum/env")'';
      serpantinum_settings._var = mkLuaInline ''require("serpantinum/settings")'';

      config = {
        input = with osConfig.services.xserver.xkb; {
          kb_layout = layout;
          kb_variant = variant;
          kb_options = options;
        };
      } // lib.optionalAttrs osConfig.my.noHardwareCursors {
        cursor.no_hardware_cursors = true;
      };

      monitor = map (m: {
        output = m.name;
        mode = "${toString m.width}x${toString m.height}@${toString m.refresh}";
        position = "${toString m.x}x${toString m.y}";
        inherit (m) scale;
      } // lib.optionalAttrs (m.transform != null) { inherit (m) transform; }) config.my.monitors;

      window_rule = [
        {
          name = "no-app-maximize";
          match.class = ".*";
          suppress_event = "maximize";
        }
      ] ++ lib.mapAttrsToList (class: o: {
        name = "transparent-${class}";
        match.class = "^${class}$";
        opacity = lib.concatMapStringsSep " " builtins.toJSON [ o.active o.inactive o.fullscreen ];
      }) config.my.transparentApps;

      gesture = { fingers = 3; direction = "horizontal"; action = "workspace"; };

      bind = map mkBind binds;

      on._args = [
        "hyprland.start"
        (mkLuaInline "function()\n${lib.concatMapStrings (c: "  ${c}\n") startup}end")
      ];
    };
  };
}
