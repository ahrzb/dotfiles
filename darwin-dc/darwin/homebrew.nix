{ pkgs, ... }:
{
  # No Command Line Tools here, so no usable /usr/bin/git. Without a git, every brew run
  # (including nix-homebrew's setup) installs Homebrew's own, which cleanup then removes.
  # brew.env is read by every `brew` invocation, unlike `onActivation.extraEnv`.
  environment.etc."homebrew/brew.env".text = ''
    HOMEBREW_GIT_PATH=${pkgs.git}/bin/git
  '';

  # Casks Homebrew doesn't ship, kept in this repo (tap `ahrzb/local`).
  nix-homebrew = {
    taps."ahrzb/homebrew-local" = builtins.path {
      path = ../homebrew-tap;
      name = "homebrew-local";
    };
    trust.casks = [
      "ahrzb/local/connect-tunnel"
      "ahrzb/local/dr-sprinto"
    ];
  };

  homebrew = {
    onActivation = {
      # Work machine: remove undeclared casks but keep their app data.
      cleanup = "uninstall";
      # `brew update` + upgrade on every switch; casks with `auto_updates` are left to their updaters.
      autoUpdate = true;
      upgrade = true;
    };

    # Listed so `brew bundle cleanup` doesn't untap it.
    taps = [ "ahrzb/local" ];

    casks = [
      "1password"
      # Google Antigravity desktop app (agent manager; not the separate `antigravity-ide`)
      "antigravity"
      # Google Antigravity CLI (`agy`). The cask turns off its self-update; it upgrades on switch.
      "antigravity-cli"
      "chatgpt"
      "claude"
      "clockify"
      "docker-desktop"
      "firefox"
      "ghostty"
      "google-chrome"
      "helium-browser"
      # Herdr desktop app (terminals and coding agents); installs herdr-core on first run
      "herdr-app"
      # Microsoft 365 Copilot (renamed upstream; same app, com.microsoft.m365copilot)
      "microsoft-copilot"
      "microsoft-teams"
      # Desktop sync client only (connects to an existing server)
      "nextcloud"
      # Missive is deployed by Fleet (root-owned); brew bundle fails on the existing app.
      "notion"
      "raycast"
      "slack"
      "spotify"
      "visual-studio-code"
      "vorssaint"
      "wispr-flow"
      "zed"
      # Sprinto compliance agent (SOC 2 device checks)
      "ahrzb/local/dr-sprinto"
      # SonicWall Connect Tunnel: VPN client for Serviceplan's SMA 1000 (mobile.serviceplan.com).
      # Replaces the App Store-only "SonicWall Mobile Connect", which this device can't install.
      "ahrzb/local/connect-tunnel"
    ];
  };
}
