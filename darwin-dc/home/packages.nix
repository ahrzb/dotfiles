{ pkgs, ... }:
{
  # Global tools only; project toolchains belong in each repo's devenv.nix.
  home.packages = with pkgs; [
    # Google Cloud; the GKE plugin lets kubectl authenticate to GKE clusters
    (google-cloud-sdk.withExtraComponents [ google-cloud-sdk.components.gke-gcloud-auth-plugin ])

    # Google Workspace (Drive, Gmail, Calendar, Sheets, …); `gws auth setup` needs gcloud logged in
    gws

    # Datadog and Notion; official release binaries packaged in ./pkgs (not in nixpkgs)
    (callPackage ./pkgs/pup.nix { })
    (callPackage ./pkgs/ntn.nix { })
    # Sentry; nixpkgs' sentry-cli is a major version behind, so also an upstream binary
    (callPackage ./pkgs/sentry-cli.nix { })

    # IaC
    opentofu
    terraform
    terraform-ls

    # Linux containers without Docker Desktop: colima runs the open-source Docker engine
    # in a Lima VM (`colima start --vm-type vz --vz-rosetta`); the docker CLI talks to it.
    colima
    docker-client

    # Public URLs for local services (unfree)
    ngrok

    # Audio/video conversion
    ffmpeg

    # Kubernetes
    kubectl
    kubernetes-helm

    # Languages
    bun
    go
    nodejs
    pnpm
    # Shadows Apple's /usr/bin/python3 and pip3 stubs: the Command Line Tools are uninstalled
    # (their bundled Python 3.9 fails Fleet's vulnerability scan), and agents call both.
    (python3.withPackages (ps: [ ps.pip ]))
    rustup
    uv
  ];
}
