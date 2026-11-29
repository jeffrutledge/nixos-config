{ pkgs }:
let
  stateFile = "\${XDG_RUNTIME_DIR}/sway-caffeine";

  reset = pkgs.writeShellApplication {
    name = "caffeine-reset";
    text = ''
      rm -f "${stateFile}"
      ${pkgs.procps}/bin/pkill -f "swayidle.*timeout 3600" || true
      ${pkgs.systemd}/bin/systemctl --user --no-block start swayidle
      ${pkgs.procps}/bin/pkill -SIGRTMIN+8 waybar || true
    '';
  };
in
{
  inherit reset;

  mkToggle =
    { lockCmd }:
    pkgs.writeShellApplication {
      name = "caffeine-toggle";
      text = ''
        if [ -f "${stateFile}" ]; then
          ${reset}/bin/caffeine-reset
        else
          touch "${stateFile}"
          ${pkgs.systemd}/bin/systemctl --user stop swayidle
          ${pkgs.swayidle}/bin/swayidle -w \
            timeout 3600 '${pkgs.systemd}/bin/systemctl suspend-then-hibernate' \
            before-sleep '${lockCmd}' \
            after-resume '${reset}/bin/caffeine-reset' \
            lock '${lockCmd}' &
          ${pkgs.procps}/bin/pkill -SIGRTMIN+8 waybar || true
        fi
      '';
    };

  status = pkgs.writeShellApplication {
    name = "caffeine-status";
    text = ''
      if [ -f "${stateFile}" ]; then
        echo '{"text": "caffeine", "class": "enabled"}'
      else
        echo '{"text": "", "class": ""}'
      fi
    '';
  };
}
