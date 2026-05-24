# Pear Desktop Plugins

Standalone source repo for custom Pear Desktop / YouTube Music plugins.

Current plugins:
- `better-fullscreen`
- `keyboard-hints`

Important:
- Pear Desktop plugins are build-time integrations, not runtime drop-ins.
- Pear Desktop expects plugins under `src/plugins/<plugin-name>` inside the app source tree.
- This repo is the source of truth for plugin code and contributions.
- Users on any system still need either:
  - a Nix flake/package that builds Pear Desktop with these plugins, or
  - a patched Pear Desktop checkout that gets built normally with `pnpm`.

## Repo layout

- `plugins/<name>/`: plugin source copied into Pear Desktop `src/plugins/<name>/`
- `scripts/install-into-pear.sh`: helper that copies plugins into a local Pear Desktop checkout

## For Nix Users

This repo is a flake. It exposes:

- `packages.<system>.default`: patched `pear-desktop`
- `packages.<system>.pear-desktop`: same package, explicit name
- `overlays.default`: overlay exposing `pear-desktop-with-plugins`
- `lib.mkPearDesktopWithPlugins`: helper for custom wiring
- `lib.pluginSource`: repo source path

For most setups, the package output is enough.

Example flake input:

```nix
{
  inputs.pear-desktop-plugins = {
    url = "github:romek-codes/pear-desktop-plugins";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
```

Example Home Manager usage:

```nix
{ pkgs, inputs, ... }:
{
  programs.pear-desktop.package =
    inputs.pear-desktop-plugins.packages.${pkgs.stdenv.hostPlatform.system}.default;
}
```

Example overlay usage:

```nix
{ pkgs, inputs, ... }:
{
  nixpkgs.overlays = [ inputs.pear-desktop-plugins.overlays.default ];

  programs.pear-desktop.package = pkgs.pear-desktop-with-plugins;
}
```

Example custom helper usage:

```nix
{ pkgs, inputs, ... }:
{
  programs.pear-desktop.package = inputs.pear-desktop-plugins.lib.mkPearDesktopWithPlugins pkgs inputs.pear-desktop-plugins.lib.pluginSource;
}
```

Notes:
- `inputs.nixpkgs.follows = "nixpkgs"` keeps this flake on the same nixpkgs revision as the rest of your system.
- If you use a local path input during development, point it at your checkout instead of the GitHub URL.

## For Windows, macOS, and Other Linux Users

This repo does not install plugins into an already-built Pear Desktop app.

Use it like this:

1. Clone this repo.
2. Clone Pear Desktop.
3. Run `scripts/install-into-pear.sh /path/to/pear-desktop`.
4. Build Pear Desktop using its normal documented `pnpm` commands.

The helper script copies:
- `plugins/better-fullscreen` to `src/plugins/better-fullscreen`
- `plugins/keyboard-hints` to `src/plugins/keyboard-hints`

After that, build Pear Desktop normally for your platform.

## Contributing

1. Edit plugin code in `plugins/<name>/`.
2. Copy it into a Pear Desktop checkout with `scripts/install-into-pear.sh /path/to/pear-desktop`.
3. Build Pear Desktop in that checkout with its normal `pnpm` workflow for your platform.
4. Launch the app and verify the plugin behavior directly.
5. Repeat until the plugin works cleanly before sending a change out for review.
