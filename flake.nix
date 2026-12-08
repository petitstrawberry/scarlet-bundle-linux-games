{
  description = "Linux games for Scarlet";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      lib = nixpkgs.lib;
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      # A release of .github/workflows/build.yml: the OpenTTD runtime and its
      # corresponding sources, packed from the same producer output.
      release = {
        version = "v0.1.0";
        runtime = "sha256-sMa7AlFrVMhw/4cKABCDqYsZjTK4snCaLjzjJvSSPq4=";
        sources = "sha256-MYkUtaFI4vLiIsYePJqq9zHT3ib3cQqpP5OJqPHh+Mc=";
      };
      asset =
        pkgs: name: hash:
        pkgs.fetchurl {
          url = "https://github.com/petitstrawberry/scarlet-bundle-linux-games/releases/download/${release.version}/${name}-${release.version}.tar.zst";
          inherit hash;
        };
    in
    {
      # Scarlet artifacts, for Scarlet images to compose:
      #
      #   scarlet-aarch64          what bundles/openttd stages
      #   scarlet-aarch64-sources  the corresponding sources of that runtime
      packages = lib.genAttrs systems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          unpack =
            name: hash:
            pkgs.runCommand "${name}-${release.version}" { nativeBuildInputs = [ pkgs.zstd ]; } ''
              mkdir $out
              zstd -dc ${asset pkgs name hash} | tar -xf - -C $out
            '';
        in
        {
          scarlet-aarch64 = unpack "openttd-aarch64" release.runtime;
          scarlet-aarch64-sources = unpack "openttd-sources" release.sources;
        }
      );
    };
}
