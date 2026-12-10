# Sentry's official CLI. nixpkgs' `sentry-cli` lags a major version behind (2.x);
# this is the upstream release binary. Bump `version` and `hash` by hand.
{
  lib,
  stdenvNoCC,
  fetchurl,
  installShellFiles,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "sentry-cli";
  version = "3.8.4";

  src = fetchurl {
    url = "https://github.com/getsentry/sentry-cli/releases/download/${finalAttrs.version}/sentry-cli-Darwin-arm64";
    hash = "sha256-+xSSPP+V7lGSRZ5WFpsSeLzqV1gXcCtUnT+cNMJeCfQ=";
  };
  # A bare executable, not an archive.
  dontUnpack = true;

  nativeBuildInputs = [ installShellFiles ];

  installPhase = ''
    runHook preInstall
    install -Dm755 $src $out/bin/sentry-cli
    runHook postInstall
  '';

  postInstall = ''
    export HOME=$TMPDIR
    installShellCompletion --cmd sentry-cli \
      --bash <($out/bin/sentry-cli completions bash) \
      --zsh <($out/bin/sentry-cli completions zsh) \
      --fish <($out/bin/sentry-cli completions fish)
  '';

  meta = {
    description = "Sentry CLI (releases, source maps, debug files, cron monitors, …)";
    homepage = "https://github.com/getsentry/sentry-cli";
    license = lib.licenses.bsd3;
    mainProgram = "sentry-cli";
    platforms = [ "aarch64-darwin" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
