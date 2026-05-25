# Pear Desktop Plugins

Standalone source repo for custom Pear Desktop / YouTube Music plugins.

## Plugin Showcase

### Better Fullscreen

- Plugin ID: `better-fullscreen`
- What it does: adds a cleaner custom fullscreen mode for YouTube Music
- Activation: press `f`

![Better Fullscreen screenshot](docs/screenshots/better-fullscreen.png)

### Keyboard Hints

- Plugin ID: `keyboard-hints`
- What it does: shows keyboard shortcut hints directly in the app UI
- Activation: press `Ctrl+f`

![Keyboard Hints screenshot](docs/screenshots/keyboard-hints.png)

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

The helper script copies every plugin directory from `plugins/` into `src/plugins/`.

After that, build Pear Desktop normally for your platform.

## Contributing

1. Edit plugin code in `plugins/<name>/`.
2. Copy it into a Pear Desktop checkout with `scripts/install-into-pear.sh /path/to/pear-desktop`.
3. Build Pear Desktop in that checkout with its normal `pnpm` workflow for your platform.
4. Launch the app and verify the plugin behavior directly.
5. Repeat until the plugin works cleanly before sending a change out for review.
