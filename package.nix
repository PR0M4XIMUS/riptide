{ lib, buildGoModule }:

buildGoModule rec {
  pname = "riptide";
  version = "1.2.0";

  src = ./.;

  # Recompute after any dependency change: run `nix build .#riptide` and copy
  # the hash from the mismatch error (CI prints it the same way).
  vendorHash = "sha256-jkLNNASxhZ92B/4fd1VmMvmaM3lSgTdNdGiMjdeOKXQ=";

  subPackages = [ "cmd/riptide" ];

  # Run the unit suite in the sandbox; only the CLI tests that need a real
  # network interface are skipped (see skipNetworkTest in cmd/riptide/cli_test.go).
  doCheck = true;
  checkPhase = ''
    RIPTIDE_SKIP_NETWORK_TESTS=1 go test ./...
  '';

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${version}"
  ];

  meta = {
    description = "Real-time network bandwidth monitor for the terminal";
    homepage = "https://github.com/PR0M4XIMUS/riptide";
    license = lib.licenses.mit;
    mainProgram = "riptide";
    platforms = lib.platforms.unix;
  };
}
