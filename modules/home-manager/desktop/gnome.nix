{ lib, config, ... }:

let
  binds = lib.filterAttrs (_: b: b.enable) config.my.keybinds;

  modifiers = { Mod = "<Super>"; Super = "<Super>"; Ctrl = "<Control>"; Shift = "<Shift>"; Alt = "<Alt>"; };
  accel =
    key:
    let
      parts = lib.splitString "+" key;
      sym = lib.last parts;
    in
    lib.concatMapStrings (m: modifiers.${m}) (lib.init parts)
    + (if lib.stringLength sym == 1 then lib.toLower sym else sym);

  native = lib.filter (b: b.gnome != null) (lib.attrValues binds);
  custom = lib.filterAttrs (_: b: b.gnome == null && b.shell == null && b.spawn != null) binds;
  customPath = name: "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/${name}";

  nativeSettings = lib.zipAttrsWith (_: lib.zipAttrsWith (_: lib.concatLists)) (
    map (b: { ${dirOf b.gnome} = { ${baseNameOf b.gnome} = [ (accel b.key) ]; }; }) native
  );

  releasedDefaults = {
    "org/gnome/shell/keybindings" = lib.genAttrs (map (i: "switch-to-application-${toString i}") (lib.range 1 9)) (_: [ ]);
    "org/gnome/desktop/wm/keybindings" = { switch-input-source = [ "XF86Keyboard" ]; switch-input-source-backward = [ "<Shift>XF86Keyboard" ]; };
  };
in
{
  dconf.settings = lib.foldl' lib.recursiveUpdate releasedDefaults [
    nativeSettings
    { "org/gnome/settings-daemon/plugins/media-keys".custom-keybindings = map (n: "/${customPath n}/") (lib.attrNames custom); }
    (lib.mapAttrs' (n: b: lib.nameValuePair (customPath n) {
      name = n;
      command = lib.escapeShellArgs b.spawn;
      binding = accel b.key;
    }) custom)
  ];
}
