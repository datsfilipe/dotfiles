set -eu

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/gpu-crash-monitor"
mkdir -p "$state_dir"
chmod 700 "$state_dir"

journalctl --boot --dmesg --follow --lines=0 --output=cat --no-pager |
  while IFS= read -r line; do
    case "$line" in
    *'ring gfx_'*' timeout'* | *'Hardware Error:'* | *'watchdog: BUG: '* | 'Out of memory:'*) ;;
    *) continue ;;
    esac

    stamp=$(date '+%Y%m%d-%H%M%S')
    report="$state_dir/$stamp.txt"
    sleep 20
    {
      printf 'Triggered: %s\n' "$line"
      printf 'Captured: %s\n\n' "$(date -Is)"
      uname -a
      printf '\nBIOS: '
      cat /sys/class/dmi/id/bios_version
      printf '\nKernel command line:\n'
      cat /proc/cmdline
      printf '\nTemperatures and fans:\n'
      sensors
      printf '\nGPU device:\n'
      lspci -nnk -s c1:00.0
      printf '\nRecent kernel log:\n'
      journalctl --boot --dmesg --since '-6 minutes' --no-pager --output=short-iso
      printf '\nRelated process and session events:\n'
      journalctl --boot --since '-6 minutes' --no-pager --output=short-iso |
        grep -Ei 'niri.service:|Process (brave|niri).*dumped core|Process (brave|niri).*terminated abnormally|amdgpu: The CS|Lost connection to Wayland compositor' |
        head -n 100 || true
      printf '\nRecent core dumps:\n'
      coredumpctl list --since '-6 minutes' --no-pager || true
    } >"$report" 2>&1
    chmod 600 "$report"
  done
