# Two identities, selected by directory under ~/repos/<host>/:
# the host's `identity.default` everywhere, the other one inside its own directories.
# Switches the git email (includeIf). GitHub uses one account everywhere, so gh isn't
# switched, and omp profiles are picked by hand (see omp.nix).
{ config, lib, ... }:
let
  cfg = config.identity;
  hosts = [
    "github.com"
    "gitlab.com"
    "codeberg.org"
  ];
  identities = {
    personal = {
      email = "ahrzb5@gmail.com";
      dirs = map (host: "${host}/ahrzb") hosts;
    };
    work = {
      email = "amirhossein.r@datachef.co";
      dirs = [ "github.com/DataChefHQ" ];
    };
  };
  other = if cfg.default == "work" then "personal" else "work";
in
{
  options.identity = {
    default = lib.mkOption {
      type = lib.types.enum [
        "personal"
        "work"
      ];
      default = "personal";
      description = "Identity used under ~/repos/<host>/ outside the other identity's directories.";
    };
  };

  config = {
    # Later includes override earlier ones: catch-all hosts first, the other identity's dirs after.
    programs.git.includes =
      map (host: {
        condition = "gitdir/i:~/repos/${host}/**";
        contents.user.email = identities.${cfg.default}.email;
      }) hosts
      ++ map (dir: {
        condition = "gitdir/i:~/repos/${dir}/**";
        contents.user.email = identities.${other}.email;
      }) identities.${other}.dirs;
  };
}
