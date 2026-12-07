{
  systemd.tmpfiles.rules = [
    "d /vault/audiobooks 0750 audiobookshelf audiobookshelf -"
    "d /vault/podcasts 0750 audiobookshelf audiobookshelf -"
  ];

  services.audiobookshelf = {
    enable = true;
    host = "127.0.0.1";
    openFirewall = false;
    port = 8000;
  };

  systemd.services.audiobookshelf.environment = {
    CONFIG_PATH = "/var/lib/audiobookshelf/config";
    METADATA_PATH = "/var/lib/audiobookshelf/metadata";
  };
}
