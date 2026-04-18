{
  sources ? import ./npins,
  system ? builtins.currentSystem,
  pkgs ? import sources.nixpkgs {
    inherit system;
    config = { };
    overlays = [ (import ./pkgs/overlay.nix) ];
  },
}:
rec {
  package = pkgs.fish;
  shell = pkgs.mkShellNoCC {
    inputsFrom = [ package ];
  };
}
