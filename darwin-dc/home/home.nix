{
  home.stateVersion = "26.05";

  # Work identity by default; ~/repos/<host>/ahrzb/ switches the git email to personal.
  identity.default = "work";

  # Commands the skills repo's link-skills.sh installs (pick-model), and strata's own
  # installer (`bun scripts/install.ts --prefix ~/.local/opt/strata` in the strata checkout).
  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.local/opt/strata/current/bin"
  ];

  programs = {
    # DataChef project environments (Inception templates). Its cd hook (zsh, nu) spawns
    # `devenv shell` in projects with a devenv.nix once trusted with `devenv allow`.
    devenv.enable = true;
    ghostty.enable = true;
    gh.enable = true;
    # ~/.aws/config (read-only; edit here, not with `aws configure` or `granted sso populate`).
    # One SSO session per organization: `aws sso login --sso-session <name>` once, then
    # `assume <profile>` or `--profile`. Roles are the IAM Identity Center permission sets.
    awscli = {
      enable = true;
      settings = {
        "sso-session datachef" = {
          sso_start_url = "https://datachef.awsapps.com/start";
          sso_region = "eu-west-1";
          sso_registration_scopes = "sso:account:access";
        };
        # sandbox-amirhossein.r (aws+sandbox-amirhossein.r@datachef.co)
        default = {
          sso_session = "datachef";
          sso_account_id = "396248155735";
          sso_role_name = "AdminAccess";
          region = "eu-west-1";
        };
        # internal-automations (aws+automations@datachef.co): read-only, plus the Stytch
        # Terraform state (iaai-stytch-config).
        "profile stytch-ro" = {
          sso_session = "datachef";
          sso_account_id = "640721796322";
          sso_role_name = "ReadOnlyWithStytchTfState";
          region = "eu-west-1";
        };
        # Client: SP Group (House of Communication). Separate SSO, so log in to it separately.
        "sso-session spgroup" = {
          sso_start_url = "https://spgroup.awsapps.com/start";
          sso_region = "eu-central-1";
          sso_registration_scopes = "sso:account:access";
        };
        # spai-os-dev (aws-spai-dev@house-of-communication.com)
        "profile spai-os-dev" = {
          sso_session = "spgroup";
          sso_account_id = "752598286276";
          sso_role_name = "spai-engineer";
          region = "eu-central-1";
        };
      };
    };
    # `assume <profile>` switches the shell to a profile from ~/.aws/config.
    granted.enable = true;
    # omp itself comes from Tern; this adds its themes to each profile.
    omp.enable = true;
    k9s.enable = true;
    zed-editor.enable = true;
  };

  # Screen saver after 10 idle minutes. The MDM password policy caps inactivity at
  # 15 minutes and requires the password immediately, so keep this at or below 900.
  # Display sleep (pmset) is left at macOS defaults.
  targets.darwin.currentHostDefaults."com.apple.screensaver".idleTime = 600;
}
