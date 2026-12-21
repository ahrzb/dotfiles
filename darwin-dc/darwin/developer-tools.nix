{ config, lib, ... }:
let
  user = config.system.primaryUser;
  # Apps started from the Dock, Finder or Raycast get launchd's PATH, not the shell's.
  # Without the Command Line Tools, /usr/bin/git, python3, cc, … are stubs that open the
  # "Install Command Line Developer Tools" dialog, so put the Nix tools first.
  appPath = lib.concatStringsSep ":" [
    "/Users/${user}/.local/bin"
    "/etc/profiles/per-user/${user}/bin"
    "/run/current-system/sw/bin"
    "/nix/var/nix/profiles/default/bin"
    "${config.homebrew.prefix}/bin"
    "/usr/local/bin"
    "/usr/bin"
    "/bin"
    "/usr/sbin"
    "/sbin"
  ];
  launchdUserConfig = "/private/var/db/com.apple.xpc.launchd/config/user.plist";
in
{
  # Applies to processes launchd starts after the next reboot.
  system.activationScripts.postActivation.text = ''
    current=$(/usr/libexec/PlistBuddy -c 'Print :PathEnvironmentVariable' ${launchdUserConfig} 2>/dev/null || true)
    if [[ "$current" != "${appPath}" ]]; then
      echo "setting the launchd PATH for apps (takes effect after a reboot)..." >&2
      launchctl config user path "${appPath}" >/dev/null
    fi
  '';
}
