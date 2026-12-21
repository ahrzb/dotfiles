### DataChef MacBook Pro (`dc-ahrzb-mbp`)

Apple Silicon, nix-darwin + home-manager. Homebrew itself is installed by `nix-homebrew`; casks are declared in `darwin/homebrew.nix`.

#### Bootstrap

```bash
# 1. Nix: https://github.com/NixOS/nix-installer (flakes enabled by default)

# 2. Hand /etc files written by the installer over to nix-darwin
sudo mv /etc/nix/nix.conf /etc/nix/nix.conf.before-nix-darwin
sudo mv /etc/nix/nix.custom.conf /etc/nix/nix.custom.conf.before-nix-darwin
for f in /etc/zshrc /etc/bashrc /etc/zshenv; do
  [ -e "$f" ] && sudo mv "$f" "$f.before-nix-darwin"
done

# 3. First activation (afterwards `darwin-rebuild` is on PATH; use `just sync`)
nix build .#darwinConfigurations.dc-ahrzb-mbp.system
sudo ./result/sw/bin/darwin-rebuild switch --flake .#dc-ahrzb-mbp
```

#### After first switch

* 1Password: enable *Settings → Developer → Use the SSH agent* and *Integrate with 1Password CLI*. SSH uses the 1Password agent for every host.
* AWS: one SSO session per organization; log in to each with `aws sso login --sso-session <name>` (`datachef`, `spgroup`). Profiles live in `home/home.nix` (`programs.awscli`): `default` is the DataChef sandbox, `stytch-ro` the read-only internal-automations account, `spai-os-dev` SP Group's SPAI dev account. Switch with `assume <profile>` or pass `--profile`.
* SP VPN (Serviceplan): *Connect Tunnel* (cask `ahrzb/local/connect-tunnel`; stands in for the App Store-only "SonicWall Mobile Connect"). Add a connection named `SP VPN`, server `mobile.serviceplan.com`, then pick a realm: `mobile` (split tunnel, company traffic only) or `mobile (non-split)` (all traffic, exits as 185.130.34.1). It can't be set up from inside the Serviceplan office network except via the guest Wi-Fi. Bump the cask's `version`/`sha256` by hand for new releases.
* Datadog (`pup`): `pup auth login` (browser OAuth; set `DD_SITE`, e.g. `datadoghq.eu`, if the org isn't on `datadoghq.com`).
* Google Cloud: `gcloud auth login` and `gcloud auth application-default login`.
* Google Workspace (`gws`): after gcloud, `gws auth setup` once (creates an OAuth client in a Cloud project), then `gws auth login -s drive,gmail,calendar,sheets,docs`. Credentials are encrypted with a key in the macOS keychain.
* Notion (`ntn`): `ntn login`.
* ngrok: `ngrok config add-authtoken <token>` (token from the ngrok dashboard).
* Sentry (`sentry-cli`): `sentry-cli login` (stores an auth token in `~/.sentryclirc`).
* Rust: `rustup default stable` once; nix installs only `rustup`.
* `pup`, `ntn` and `sentry-cli` aren't in nixpkgs (or lag there); `home/pkgs/` pins their release binaries, so `nix flake update` doesn't bump them. Update `version` and `hash` there by hand (`ntn update` and `sentry-cli update` can't write to the Nix store).
* Identities: work by default under `~/repos/<host>/`; `~/repos/<host>/ahrzb/` is personal. That switches the git email. Outside `~/repos/<host>/`, git refuses to commit (no global email).
  * GitHub: one personal account everywhere (DataChef uses it too); `gh auth login` once. gh is also git's HTTPS credential helper.
* Shell: Ghostty starts a login zsh (environment) that execs nushell. `assume` works in nu too.
* Projects: DataChef repos use devenv. Run `devenv allow` once per repo; then `cd` into it starts `devenv shell` (nushell) and leaving the directory exits it. Don't add a `.envrc` with `use devenv` to those repos, or direnv would load it too. direnv is for flake repos (`use flake`), e.g. this one.
* No Xcode Command Line Tools (CLT): their bundled Python 3.9 fails DataChef's Fleet vulnerability scan, and no CLT release updates it. Nix supplies git and python3/pip3; compilers come from devenv shells.
  * Without the CLT, `/usr/bin/git`, `python3`, `cc`, `make`, … are Apple stubs that open the "Install Command Line Developer Tools" dialog. Terminals find the Nix tools first. Apps started from the Dock, Finder or Raycast get launchd's PATH instead, so `darwin/developer-tools.nix` sets that to Nix-first (`launchctl config user path`; takes effect after a reboot).
  * Homebrew uses Nix's git (`HOMEBREW_GIT_PATH` in `/etc/homebrew/brew.env`, set in `darwin/homebrew.nix`); otherwise every `brew` run installs Homebrew's own git.
  * If the dialog still appears, click **Cancel**: only that command fails. Installing brings the Fleet finding back. Software Update keeps listing a CLT update (SIP keeps the old receipts); skip it.
  * Still needs the CLT: apps that call `/usr/bin/git` by full path, Homebrew formulae built from source, Xcode builds.
  * Remove a reinstalled CLT: `sudo rm -rf /Library/Developer/CommandLineTools && sudo xcode-select --reset`.
* omp is Tern's: Tern installs and updates it (`~/.local/bin/omp` links to Tern's copy); Nix only adds its themes. Pick the profile by hand: `omp --profile work`, `omp --profile personal` (or `OMP_PROFILE`); plain `omp` is the default profile.
  * Log in once in each profile you use.
  * omp browser relay (lets omp drive your logged-in Chrome tabs): run `omp browser-relay install`, then in Chrome open `chrome://extensions`, enable *Developer mode*, *Load unpacked* `~/.omp/browser-relay/extension`. One extension serves every profile; run `omp --profile <name> config set browser.relay true` in each.
  * DataChef Pantry skills (work profile; the Claude org already ships them to Claude Code): `omp --profile work plugin marketplace add DataChefHQ/datachef-pantry` and `omp --profile work plugin install pantry@datachef-pantry`. The catalog has no version, so a plain `omp plugin upgrade` skips it; refresh with `omp --profile work plugin marketplace update datachef-pantry && omp --profile work plugin upgrade pantry@datachef-pantry`.
