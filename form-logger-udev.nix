{ pkgs, ... }:
{
  services.udev.packages = [
    (pkgs.writeTextFile {
      name = "form-logger-udev";
      destination = "/etc/udev/rules.d/70-form-logger.rules";
      text = ''
        SUBSYSTEM=="tty", ATTRS{idVendor}=="2e8a", ATTRS{idProduct}=="000a", TAG+="uaccess"
      '';
    })
  ];
}
