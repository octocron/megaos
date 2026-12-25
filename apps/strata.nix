{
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
  systemd.services = {
    strata-install = {
      description = "Install Strata Terminal for ${username}";
      path = with pkgs; [
        curl
        wget
        gnutar
        gzip
        xz
        coreutils
        gnused
        gnugrep
        findutils
      ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ConditionPathExists = "!${strataBin}";
        User = username;
        Environment = [ "HOME=${home}" ];
        ExecStart = "${pkgs.bash}/bin/bash ${strataInstallSh}";
        TimeoutStartSec = 900;
      };
    };

    strata = {
      description = "Strata LLM inference server (qwen3.8-125b-q4)";
      path = [
        pkgs.curl
        pkgs.wget
      ];
      wants = [ "strata-install.service" ];
      after = [ "strata-install.service" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        User = username;
        Environment = [ "HOME=${home}" ];
        ExecStart = "${strataBin} launch --model qwen3.8-125b-q4 --vram 16 --ram 80 --yes --no-tui";
        Restart = "always";
        RestartSec = 5;
        TimeoutStartSec = 0;
      };
    };
  };
}
