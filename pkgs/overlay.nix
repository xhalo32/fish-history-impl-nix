final: prev: {
  fish = final.callPackage ./fish.nix { fish = prev.fish; };
}
