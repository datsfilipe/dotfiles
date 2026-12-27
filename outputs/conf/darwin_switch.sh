set -euo pipefail

main() {
  local host="$1"
  local mode="${2:-default}"
  if [[ "$host" == "dtsf-mac" && "$(id -un)" == "dtsf" ]]; then
    host="dtsf-mac-dtsf"
  fi

  local rebuild
  rebuild="$(command -v darwin-rebuild)"
  local args=(switch --flake ".#$host")

  case "$mode" in
    debug) args+=(--show-trace --verbose) ;;
    update) nix flake update ;;
    default) ;;
    *) printf 'Unknown switch mode: %s\n' "$mode" >&2; return 2 ;;
  esac

  sudo -H "$rebuild" "${args[@]}"
}

main "$@"
