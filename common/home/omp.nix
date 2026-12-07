# omp itself is Tern's (it updates itself; ~/.local/bin/omp links to it), not installed by Nix.
# Profiles are picked by hand: plain `omp` is the default one, `omp --profile <name>` (or
# OMP_PROFILE) a named one. `programs.omp.enable` installs the custom themes into each profile
# (every profile reads its own `agent/themes`; select one with `omp config set theme.dark <name>`).
{
  config,
  inputs,
  lib,
  ...
}:
let
  themes = {
    "titanium-dracula.json" = "${inputs.omp-theme-titanium-dracula}/titanium-dracula.json";
  };
  agentDirs = [
    ".omp/agent"
    ".omp/profiles/personal/agent"
    ".omp/profiles/work/agent"
  ];
in
{
  options.programs.omp.enable = lib.mkEnableOption "omp themes in every omp profile";

  config = lib.mkIf config.programs.omp.enable {
    home.file = lib.listToAttrs (
      lib.concatMap (
        dir:
        lib.mapAttrsToList (
          name: source: lib.nameValuePair "${dir}/themes/${name}" { inherit source; }
        ) themes
      ) agentDirs
    );
  };
}
