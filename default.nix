{
  lib,
  buildNpmPackage,
  fetchurl,
  nodejs,
  makeWrapper,
}:
buildNpmPackage rec {
  pname = "slidev";
  version = "52.13.0";

  src = fetchurl {
    url = "https://registry.npmjs.org/@slidev/cli/-/cli-${version}.tgz";
    hash = "sha256-EVcgNdnHl4p99CQISXfKWG4LKhAaH1WbN1eAJBGOEv4=";
  };

  # Use the pre-computed hash - this bypasses lockfile check in the fetcher
  npmDepsHash = "sha256-pcPZR9Qm3SjMexKKicDEEIP/0SqEkILXm7KrbR4uHqM=";

  inherit nodejs;

  # Copy the vendored package-lock.json into src after unpacking
  # Note: sourceRoot is "package" so we're already inside it when postPatch runs
  postPatch = ''
    cp ${./package-lock.json} package-lock.json
  '';

  dontNpmBuild = true;

  nativeBuildInputs = [makeWrapper];

  installPhase = ''
    runHook preInstall

    # We're already in the 'package' directory (sourceRoot is set by buildNpmPackage)

    # Move node_modules to output
    mkdir -p $out/lib/node_modules
    mv node_modules $out/lib/

    # Copy rest of package
    mkdir -p $out/lib/slidev
    cp -r bin dist skills template.md LICENSE README.md $out/lib/slidev/ 2>/dev/null || true

    # Create bin directory and symlink the CLI
    mkdir -p $out/bin
    ln -s $out/lib/slidev/bin/slidev.mjs $out/bin/slidev

    runHook postInstall
  '';

  meta = with lib; {
    description = "Presentation slides for developers";
    homepage = "https://sli.dev";
    license = licenses.mit;
    maintainers = [];
    platforms = platforms.linux ++ platforms.darwin;
  };
}
