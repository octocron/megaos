{
  config,
  lib,
  pkgs,
  ...
}:
let
  rustMotd = pkgs.writeShellScript "rust-motd-login" ''
    export PATH="${
      lib.makeBinPath [
        pkgs.bash
        pkgs.figlet
        pkgs.inetutils
      ]
    }:$PATH"

    exec ${pkgs.rust-motd}/bin/rust-motd /etc/rust-motd.kdl
  '';
in
{
  environment.systemPackages = [
    pkgs.rust-motd
  ];

  environment.etc."rust-motd.kdl".text = ''
    global {
      version "1.0"
      progress-full-character "━"
      progress-empty-character "─"
      progress-prefix "["
      progress-suffix "]"
      time-format "%Y-%m-%d %H:%M:%S %Z"
    }

    components {
      command "hostname | figlet -f slant"
      memory swap-pos="beside"

      filesystems {
        filesystem name="/" mount-point="/"
        filesystem name="Vault" mount-point="/vault"
      }

      service-status {
        service display-name="AudioBookshelf" unit="audiobookshelf.service"
        service display-name="Caddy" unit="caddy.service"
        service display-name="Cron" unit="cron.service"
        service display-name="Hermes" unit="hermes-agent.service"
        service display-name="Immich" unit="immich-server.service"
        service display-name="Jellyfin" unit="jellyfin.service"
        service display-name="Kavita" unit="kavita.service"
        service display-name="Navidrome" unit="navidrome.service"
        service display-name="Nebula" unit="nebula@megaport.service"
        service display-name="Gooberville" unit="satisfactory.service"
        service display-name="Gooberplus" unit="satisfactory-plus.service"
        service display-name="SSH" unit="sshd.service"
        service display-name="Strata" unit="strata.service"
      }
      docker title="Podman Services" socket="unix:///run/podman/podman.sock" {
        container display-name="MeTube" docker-name="/metube"
        container display-name="Byparr" docker-name="/byparr"
      }
      load-avg format="Load: {one:.02} {five:.02} {fifteen:.02}"

      uptime prefix="Uptime"
      last-run
    }
  '';

  # NOTE: rust-motd is generated at SSH login
  security.pam.services.sshd = {
    showMotd = lib.mkForce false;

    rules.session.rust-motd = {
      enable = true;
      order = 12300;
      control = "optional";
      modulePath = "${config.security.pam.package}/lib/security/pam_exec.so";
      args = [
        "stdout"
        "${rustMotd}"
      ];
    };
  };
}
