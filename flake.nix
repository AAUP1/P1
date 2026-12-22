# Builds the terminal program on Linux. It is a Windows program (it uses
# windows.h), so it is cross-compiled with MinGW.
#
#   nix run .#build        # the whole build, writes program.exe
#   nix develop            # a shell for working on it, with make
{
  description = "Tools to build the P1 project";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs, ... }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;

      # The makefile calls plain `gcc`, which here is the MinGW compiler. GCC 14
      # turned mismatched pointer types, which this code has, into an error.
      gcc = pkgs.writeShellScriptBin "gcc" ''
        exec x86_64-w64-mingw32-gcc -Wno-incompatible-pointer-types "$@"
      '';
    in
    {
      # The whole build, for `nix run .#build` from any directory of the repository.
      # Each step runs in the dev shell below, which has the tools.
      packages.x86_64-linux.build = pkgs.writeShellApplication {
        name = "build";
        text = ''
          develop() { nix --extra-experimental-features "nix-command flakes" develop path:${self} --command "$@"; }
          root=$(git rev-parse --show-toplevel)
          cd "$root"

          develop make

          echo "Built $root/program.exe"
        '';
      };

      # The shell of the cross package set, so the compiler finds MinGW's thread library.
      devShells.x86_64-linux.default = pkgs.pkgsCross.mingwW64.mkShell {
        nativeBuildInputs = [
          gcc
          pkgs.gnumake
        ];

        # Nixpkgs' format hardening makes an error of printf with a non-literal format.
        hardeningDisable = [ "format" ];
      };
    };
}
