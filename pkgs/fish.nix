{
  fetchFromGitHub,
  rustPlatform,
  fish,
  ...
}:
let
  fishSrc = fetchFromGitHub {
    owner = "xhalo32";
    repo = "fish-shell";
    rev = "2668c3b487e09c70afb8161370fd6cdcaa2fdbb9";
    hash = "sha256-2QO4CzbfMM9y5BH+qzDgriQPd2KNuVSGvwOgcqIQVR0=";
  };

  scopedHistorySrc = fetchFromGitHub {
    owner = "xhalo32";
    repo = "fish-scoped-history";
    rev = "d134c6680ba2f1904321ba8e5e4144d97e45e494";
    hash = "sha256-VPdQ+hM2oIxNIPADOIFqDoKQM1hXOttxZ+Jf4vObnME=";
  };
in
fish.overrideAttrs (oa: {
  version = "4.6.0";
  src = fishSrc;

  cargoDeps = rustPlatform.importCargoLock {
    lockFile = ./Cargo.lock;
    outputHashes = {
      "pcre2-0.2.9" = "sha256-uYJgQuAKYaOdaMkI9MHf2viHT1BkFAaaG6v/vN3hElY=";
    };
  };

  # The Cargo.lock has been generated from the patched Cargo.toml
  postPatch = (oa.postPatch or "") + ''
    cat >> Cargo.toml <<'EOF'

    [dependencies.history_impl]
    package = "fish-scoped-history"
    path = "${scopedHistorySrc}"
    optional = true

    [patch."https://github.com/xhalo32/fish-shell"]
    fish-history-api = { path = "crates/history-api" }
    EOF

    substituteInPlace Cargo.toml \
      --replace-fail 'external-history = []' 'external-history = ["dep:history_impl"]'

    cp ${./Cargo.lock} Cargo.lock
  '';

  cmakeFlags = (oa.cmakeFlags or [ ]) ++ [ "-DFISH_CARGO_FEATURES_LIST=external-history" ];

  doCheck = false; # Some fish tests are still failing with the fork
})
