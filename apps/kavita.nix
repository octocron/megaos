{ config, ... }: {
  users.users.kavita.extraGroups = [ "media" ];

  systemd.tmpfiles.rules = [
    "d /vault/books 2775 megacron media -"
  ];

  sops.secrets."kavita/token_key" = {
    owner = "kavita";
    mode = "0400";
  };

  services.kavita = {
    enable = true;
    settings = {
      IpAddresses = "127.0.0.1";
      Port = 5000;
      TokenKey = "@token_key@";
    };
    credentials.token_key = config.sops.secrets."kavita/token_key".path;
  };
}
