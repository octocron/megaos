{
  users.users.navidrome.extraGroups = [ "media" ];

  services.navidrome = {
    enable = true;
    openFirewall = false;
    settings = {
      Address = "127.0.0.1";
      Port = 4533;
      MusicFolder = "/vault/music";
    };
  };
}
