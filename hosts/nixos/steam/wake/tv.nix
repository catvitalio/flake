{
  devices,
  lib,
  pkgs,
  ...
}:

let
  tvIp = devices.tv.lanIp;
  tvMac = devices.tv.mac;
  tvTarget = "${tvIp}:5555";
  hdmiInput = "com.tcl.tvinput/.TvPassThroughService/HW15";
  hdmiUri = "content://android.media.tv/passthrough/com.tcl.tvinput%2F.TvPassThroughService%2FHW15";

  adb = lib.getExe' pkgs.android-tools "adb";
  python = lib.getExe pkgs.python3;
  loginctl = "${pkgs.systemd}/bin/loginctl";

  sendWol = pkgs.writeShellScript "tv-wol" ''
    ${python} -c '
    import socket, sys
    mac = bytes.fromhex(sys.argv[1].replace(":", ""))
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
        s.setsockopt(socket.SOL_SOCKET, socket.SO_BROADCAST, 1)
        s.sendto(b"\xff" * 6 + mac * 16, ("255.255.255.255", 9))
    ' ${lib.escapeShellArg tvMac}
  '';

  adbSession =
    name: body:
    pkgs.writeShellScript name ''
      set -eu
      PATH=${
        lib.makeBinPath [
          pkgs.coreutils
          pkgs.gnugrep
        ]
      }
      export HOME=/var/lib/tv-adb
      export ANDROID_ADB_SERVER_PORT=5038

      mkdir -p "$HOME" /run/tv-adb
      exec 8> /run/tv-adb/lock
      ${pkgs.util-linux}/bin/flock -w 25 8
      trap '${adb} kill-server >/dev/null 2>&1 || true' EXIT

      adb_connect() {
        local retries=$1
        local send_wol=$2
        for i in $(seq 1 "$retries"); do
          if [ "$send_wol" = 1 ] && [ "$i" -eq 2 ]; then
            ${sendWol} || true
          fi
          timeout 2 ${adb} connect ${lib.escapeShellArg tvTarget} >/dev/null 2>&1 || true
          if [ "$(timeout 2 ${adb} -s ${lib.escapeShellArg tvTarget} get-state 2>/dev/null || true)" = "device" ]; then
            return 0
          fi
          sleep 1
        done
        return 1
      }

      tv_shell() {
        timeout 5 ${adb} -s ${lib.escapeShellArg tvTarget} shell "$@"
      }

      ${body}
    '';

  # Wake the TV (using WoL fallback if ADB sleeps in deep standby) and switch to
  # HDMI 1. Re-apply the input after a short delay because TCL Google TV often
  # restores its previous input right after waking up.
  turnTvOn = adbSession "tv-on" ''
    if ! adb_connect 15 1; then
      echo "TV did not become reachable over ADB at ${tvTarget}" >&2
      exit 1
    fi

    wakefulness=$(tv_shell "dumpsys power" | grep -m1 "mWakefulness=" || true)
    was_asleep=0
    case "$wakefulness" in
      *Awake*) ;;
      *)
        was_asleep=1
        tv_shell input keyevent KEYCODE_WAKEUP
        sleep 2
        ;;
    esac

    tv_shell am start -a android.intent.action.VIEW -d ${lib.escapeShellArg hdmiUri} >/dev/null
    if [ "$was_asleep" = 1 ]; then
      sleep 2
      current=$(tv_shell getprop sys.tcl.inputid | tr -d '\r')
      if [ "$current" != ${lib.escapeShellArg hdmiInput} ]; then
        tv_shell am start -a android.intent.action.VIEW -d ${lib.escapeShellArg hdmiUri} >/dev/null
      fi
    fi
    echo "TV awake on HDMI 1 (${hdmiInput})"
  '';

  # Only put the TV to sleep if it is currently awake and displaying our HDMI 1
  # input, so suspending the PC never turns off the TV while watching something else.
  turnTvOff = adbSession "tv-off" ''
    if ! adb_connect 2 0; then
      echo "TV unreachable over ADB, skipping standby"
      exit 0
    fi

    wakefulness=$(tv_shell "dumpsys power" | grep -m1 "mWakefulness=" || true)
    case "$wakefulness" in
      *Awake*) ;;
      *)
        echo "TV is already asleep"
        exit 0
        ;;
    esac

    current=$(tv_shell getprop sys.tcl.inputid | tr -d '\r')
    if [ "$current" != ${lib.escapeShellArg hdmiInput} ]; then
      echo "TV is on another input ($current), leaving it on"
      exit 0
    fi

    tv_shell input keyevent KEYCODE_SLEEP
    echo "put TV into standby over ADB"
  '';

  tvControlAllowed = pkgs.writeShellScript "tv-control-allowed" ''
    session=$(${loginctl} show-seat seat0 -p ActiveSession --value 2>/dev/null)
    [ -n "$session" ] || exit 0
    case "$(${loginctl} show-session "$session" -p Desktop --value 2>/dev/null)" in
      [Gg][Nn][Oo][Mm][Ee]*) ;;
      *) exit 0 ;;
    esac

    for status in /sys/class/drm/card*-*/status; do
      name=''${status%/status}
      name=''${name##*/}
      case "$name" in
        *HDMI-A-1) continue ;;
      esac
      [ "$(cat "$status" 2>/dev/null)" = connected ] && exit 1
    done
    exit 0
  '';

  sleepTargets = [
    "suspend.target"
    "hibernate.target"
    "hybrid-sleep.target"
  ];
in
{
  systemd.services.tv-on = {
    description = "Turn the TV on and switch to HDMI 1 over ADB";
    after = sleepTargets ++ [ "tv-off.service" ];
    wantedBy = sleepTargets;
    serviceConfig = {
      Type = "oneshot";
      StateDirectory = "tv-adb";
      ExecCondition = tvControlAllowed;
      ExecStart = turnTvOn;
      TimeoutStartSec = "45s";
    };
  };

  systemd.services.tv-off = {
    description = "Put the TV into standby over ADB before suspending";
    before = [ "sleep.target" ];
    wantedBy = [ "sleep.target" ];
    serviceConfig = {
      Type = "oneshot";
      StateDirectory = "tv-adb";
      ExecCondition = tvControlAllowed;
      ExecStart = turnTvOff;
      TimeoutStartSec = "20s";
    };
  };
}
