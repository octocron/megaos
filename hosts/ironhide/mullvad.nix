{ config, ... }: {
  sops.secrets.mullvad-wg-private = {
    owner = "root";
    group = "root";
    mode = "0400";
  };

  networking.wg-quick.interfaces.mullvad = {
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
}
