# slidev-nix

Nix packaging for [Slidev](https://sli.dev) - Presentation slides for developers.

## Features

- Native Nix package for `@slidev/cli`
- Flake support for easy integration
- Works on Linux and macOS (x86_64 and aarch64)

## Usage

### As aflake input

```nix
# your-project/flake.nix
{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    slidev.url = "github:yourname/slidev-nix";
  };

  outputs = { self, nixpkgs, slidev }: let
    pkgs = import nixpkgs {
      system = "x86_64-linux";
      overlays = [ slidev.overlays.default ];
    };
  in {
    devShells.${pkgs.system}.default = pkgs.mkShell {
      buildInputs = [ pkgs.slidev ];
    };

    apps.${pkgs.system}.serve = {
      type = "app";
      program = "${pkgs.slidev}/bin/slidev";
    };
  };
}
```

### Quick commands

```bash
# Run slidev
nix run github:yourname/slidev-nix

# Build the package
nix build github:yourname/slidev-nix

# Enter dev shell with slidev available
nix develop github:yourname/slidev-nix
```

### From this repo

```bash
# Build the package
nix build

# Run slidev
nix run .#slidev

# Enter dev shell
nix develop
```

## Updating to a new version

When a new version of slidev is released:

1. Update the version in `default.nix`
2. Run the update script:

   ```bash
   ./update.sh
   ```

   This will:
   - Download the new npm package
   - Compute the new src hash
   - Compute the new npmDepsHash

3. Verify the build works:
   ```bash
   nix build
   ```

## For Nixpkgs submission

The `default.nix` file is designed to be mostly compatible with nixpkgs submission. Key considerations:

- Uses `buildNpmPackage` from nixpkgs
- No external inputs besides nixpkgs
- Vendored `package-lock.json` is included in the repo
- The `npmDepsHash` must be computed using `prefetch-npm-deps`

To prepare for nixpkgs submission:

1. Remove the flake.nix (nixpkgs uses the package.nix pattern)
2. Rename `default.nix` to `slidev-cli.nix`
3. Update meta.maintainers
4. The hash computation is handled by nixpkgs' CI

## License

MIT - See the original [slidev license](https://github.com/slidevjs/slidev/blob/main/LICENSE).
