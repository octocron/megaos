{ config, ... }: {
  # NOTE: Mullvad Check: sudo -u qbittorrent curl -s --resolve am.i.mullvad.net:443:$(getent hosts am.i.mullvad.net | awk 'NR==1{print $1}') https://am.i.mullvad.net/json
  sops.secrets.mullvad-wg-private = {
    owner = "root";
    group = "root";
    mode = "0400";
  };

  networking = {
    wg-quick.interfaces.mullvad = {
      address = [
        "10.71.185.7/32"
      ];
      dns = [ ]; # NOTE: stops from rewriting unbound
      table = "51820"; # NOTE: stops iface from becoming the host default route
      privateKeyFile = config.sops.secrets.mullvad-wg-private.path;
      peers = [
        {
          publicKey = "hC+xgvC/KTutW4crmQx+XEyT5ihy9EIjt7dON4eK0XY=";
          allowedIPs = [ "0.0.0.0/0" ];
          endpoint = "23.162.8.3:51820";
          persistentKeepalive = 25;
        }
      ];
      preUp = ''
        ip rule add pref 100 uidrange ${toString config.users.users.qbittorrent.uid}-${toString config.users.users.qbittorrent.uid} lookup 51820
      '';
      preDown = ''
        ip rule del pref 100 uidrange ${toString config.users.users.qbittorrent.uid}-${toString config.users.users.qbittorrent.uid} lookup 51820
      '';
    };

    # INFO: kill-switch------------------------------------------------------------->
    nftables.tables."killswitch" = {
      family = "inet";
      content = ''
        chain post {
          type filter hook postrouting priority 0; policy accept;
          meta skuid ${toString config.users.users.qbittorrent.uid} ip daddr 127.0.0.0/8 accept
          meta skuid ${toString config.users.users.qbittorrent.uid} meta oifname != "mullvad" drop
        }
      '';
    };
  };
}
