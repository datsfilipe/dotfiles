switch_command := if os() == "macos" { "/bin/bash outputs/conf/darwin_switch.sh" } else { "sudo nixos_switch" }

default:
  @just --list

history:
  nix profile history --profile /nix/var/nix/profiles/system

wipe-history:
  sudo nix profile wipe-history --profile /nix/var/nix/profiles/system  --older-than 7d

gc:
  sudo nix-collect-garbage --delete-older-than 7d
  nix-collect-garbage --delete-older-than 7d

verify:
  nix store verify --all

fmt:
  alejandra .
  find . -type f -name "*.kdl" ! -name "kdlfmt.kdl" -exec kdlfmt format --kdl-version v1 {} +
  find . -type f -name "*.qml" ! -path "./.direnv/*" ! -path "./result/*" -exec qmlformat --ignore-settings -i -w 2 -l unix {} +
  find . -type f -name "*.sh" ! -path "./.direnv/*" -exec shfmt -i 2 -w {} +
  find . -type f -name "*.fish" ! -path "./.direnv/*" -exec fish_indent -w {} +

build target mode="default":
  nixos_build {{target}} {{mode}}

switch target mode="default":
  {{switch_command}} {{quote(target)}} {{quote(mode)}}

update target mode="update":
  {{switch_command}} {{quote(target)}} {{quote(mode)}}

archbox:
  distrobox assemble create --file ~/.config/distrobox/containers.ini
  distrobox enter arch -- true

bootstrap-keys:
  nix-shell -p ssh-to-age age --run ./scripts/bootstrap-keys.sh

secrets:
  nix-shell -p sops ssh-to-age --run 'SOPS_AGE_KEY="$(ssh-to-age -private-key -i ~/.ssh/alt_key)" sops modules/secrets/secrets.yaml'

reconnect-gdrive:
  ./scripts/reconnect-gdrive.sh

test:
  run_lib_tests
