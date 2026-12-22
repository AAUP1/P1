# Shell for building the terminal program on Linux. It is a Windows program
# (it uses windows.h), so the shell cross-compiles it with MinGW:
#
#   nix develop -c make        # writes program.exe
{
  description = "Tools to build the P1 project";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;

      # The makefile calls plain `gcc`, which here is the MinGW compiler. GCC 14
      # turned mismatched pointer types, which this code has, into an error.
      gcc = pkgs.writeShellScriptBin "gcc" ''
        exec x86_64-w64-mingw32-gcc -Wno-incompatible-pointer-types "$@"
      '';
    in
    {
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
