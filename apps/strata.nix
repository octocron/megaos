{
  config,
  pkgs,
  username,
  ...
}:
let
  home = "/home/${username}";
  strataBin = "${home}/.local/bin/strata";
  strataInstallSh = pkgs.fetchurl {
    url = "https://github.com/Niko1221/Strata/releases/download/v0.2.44/install.sh";
    hash = "sha256-eNzSXzJjQ2+a+LDNGXNIWQl2EPWG0FV7e0ifVudKYdw=";
  };
in
{
  programs.nix-ld.enable = true;

  systemd.services = {
    strata-install = {
      description = "Install Strata Terminal for ${username}";
      path = [ config.system.path ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ConditionPathExists = "!${strataBin}";
        User = username;
        Group = "users";
        Environment = [ "HOME=${home}" ];
        ExecStart = "${pkgs.bash}/bin/bash ${strataInstallSh}";
        TimeoutStartSec = 900;
        MemoryHigh = "72G";

        # make a cleanup failure not abort the whole switch
        SuccessExitStatus = [
          0
          1
        ];
      };
    };

    strata = {
      description = "Strata LLM inference server (iq3_xxs)";
      path = [ config.system.path ];
      wants = [ "strata-install.service" ];
      after = [ "strata-install.service" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        User = username;
        Environment = [
          "HOME=${home}"
          "LD_LIBRARY_PATH=/run/opengl-driver/lib"
        ];
        ExecStart = "${strataBin} launch --model iq3_xxs --context 64k --access lan --no-tui --yes --data-dir /vault/strata";
        TimeoutStartSec = 0;
      };
    };
  };
}
