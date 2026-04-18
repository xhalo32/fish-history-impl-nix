# Fish custom history provider demo

This is a nix build/demo of my [refactoring of fish-shell](https://github.com/xhalo32/fish-shell/tree/history-provider) which decouples history from the shell allowing custom providers to be built with Rust.
This demo overrides the default YAML history implementation with [fish-scoped-history](https://github.com/xhalo32/fish-scoped-history).

Try it with:

```
nix-build -A package
result/bin/fish
```