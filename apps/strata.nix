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
    hash = "sha256-78dcd25f3263436f9af8b0cd19734859097610f586d0557b7b489f56e74a61dc";
  };
in
{
  systemd.services = {
    # ── One-shot install: only runs while `strata` is missing ──
    strata-install = {
      description = "Install Strata Terminal for ${username}";
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ConditionPathExists = "!${strataBin}"; # skip once installed
        User = username;
        Environment = [ "HOME=${home}" ];
        ExecStart = "${pkgs.bash}/bin/bash ${strataInstallSh}";
        TimeoutStartSec = 900;
      };
    };

    # ── Server: qwen3.8-125b-q4, 11.5GB VRAM / 52GB RAM presets ──
    strata = {
      description = "Strata LLM inference server (qwen3.8-125b-q4)";
      wants = [ "strata-install.service" ];
      after = [ "strata-install.service" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        User = username;
        Environment = [ "HOME=${home}" ];
        ExecStart = "${strataBin} launch --model qwen3.8-125b-q4 --vram 16 --ram 80 --yes --no-tui";
        Restart = "always";
        RestartSec = 5;
        TimeoutStartSec = 0; # first run downloads the ~70GB model — don't kill it
      };
    };
  };
}
