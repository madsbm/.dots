{ lib, config, osConfig, pkgs, inputs, ... }:

let
  str = builtins.toJSON;
  primary = lib.findFirst (m: m.primary) null config.my.monitors;
  transforms = [ "normal" "90" "180" "270" "flipped" "flipped-90" "flipped-180" "flipped-270" ];

  mkOutput = m: ''
    output ${str m.name} {
        mode "${toString m.width}x${toString m.height}@${toString m.refresh}"
        position x=${toString m.x} y=${toString m.y}
        scale ${str m.scale}
        ${lib.optionalString (m.transform != null) "transform ${str (builtins.elemAt transforms m.transform)}"}
    }
  '';

  mkOpacityRule = id: o: ''
    window-rule {
        match app-id=${str "^${id}$"}
        opacity ${str o.active}
    }
    window-rule {
        match app-id=${str "^${id}$"} is-active=false
        opacity ${str o.inactive}
    }
  '';

  mkBind =
    b:
    let
      spawned = b.niri == null;
      action = if spawned then "spawn ${lib.concatMapStringsSep " " str b.command}" else b.niri;
      props =
        lib.optionalString (!b.repeat) " repeat=false"
        + lib.optionalString (b.locked && spawned) " allow-when-locked=true";
    in
    "    ${b.key}${props} { ${action}; }";

  binds = lib.filter (b: b.enable && (b.niri != null || b.command != null)) (lib.attrValues config.my.keybinds);

  xkb = osConfig.services.xserver.xkb;
in
{
  imports = [ ./serpantinum.nix ];

  wayland.systemd.target = "niri.service";

  home.packages = [ pkgs.xwayland-satellite ];

  xdg.configFile."niri/serpantinum".source = "${inputs.serpantinum}/compositors/niri/config";

  xdg.configFile."niri/config.kdl".text = ''
    include "serpantinum/env.kdl"
    include "serpantinum/layout.kdl"

    hotkey-overlay {
        skip-at-startup
    }

    input {
        keyboard {
            xkb {
                layout ${str xkb.layout}
                variant ${str xkb.variant}
                options ${str xkb.options}
            }
        }
    }

    ${lib.optionalString osConfig.my.noHardwareCursors ''
    debug {
        disable-cursor-plane
    }
    ''}
    ${lib.concatMapStrings mkOutput config.my.monitors}
    ${lib.concatStrings (lib.mapAttrsToList mkOpacityRule config.my.transparentApps)}
    spawn-at-startup "serpantinumd" "start"
    ${lib.optionalString (primary != null) ''spawn-at-startup "niri" "msg" "action" "focus-monitor" ${str primary.name}''}

    binds {
    ${lib.concatMapStringsSep "\n" mkBind binds}
    }
  '';
}
