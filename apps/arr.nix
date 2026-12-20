{ username, ... }: {
  # INFO: Acquisition stack. Playback stays in jellyfin.nix.
  # NOTE: Indexers, API keys, and most logins are set in each WebUI.
  # ── User ────────────────────────────────────────────────────────
  users = {
    groups.media = { };
    users = {
      bazarr.extraGroups = [ "media" ];
      jellyfin.extraGroups = [ "media" ];
      lidarr.extraGroups = [ "media" ];
      megacron.extraGroups = [ "media" ];
      qbittorrent = {
        extraGroups = [ "media" ];
        uid = 1080;
      };
      radarr.extraGroups = [ "media" ];
      sonarr.extraGroups = [ "media" ];
    };
  };

  # ── Folders ────────────────────────────────────────────────────────
  systemd.tmpfiles.rules = [
    "d /downloads/complete 2775 megacron media -"
    "d /downloads/incomplete 2775 megacron media -"
    "d /vault/movies 2775 megacron media -"
    "d /vault/music 2775 megacron media -"
    "d /vault/tv 2775 megacron media -"
  ];

  # ── Services ────────────────────────────────────────────────────────
  services = {
    bazarr = {
      enable = true;
      group = "media";
      openFirewall = false;
    };
    lidarr = {
      enable = true;
      group = "media";
      openFirewall = false;
    };
    prowlarr = {
      enable = true;
      openFirewall = false;
    };
    qbittorrent = {
      enable = true;
      group = "media";
      openFirewall = false;
      torrentingPort = 6881;
      webuiPort = 8181;
      serverConfig = {
        LegalNotice.Accepted = true;
        BitTorrent.Session = {
          DefaultSavePath = "/downloads/complete";
          TempPath = "/downloads/incomplete";
          TempPathEnabled = true;
        };
        Preferences.WebUI = {
          Username = username;
          # INFO: nix run git+https://codeberg.org/feathecutie/qbittorrent_password -- -p 'password'
          Password_PBKDF2 = "sGS/31UtsCJJYJw29XdcnA==:PuMqkZGJVz50eLvjMY3OBZ3LWfMchCgPMIwKCD8ejE7WGiNupQ1T/0YTXf86j/Y6UY8OunCu82I1quLHBvlJ7w==";
          CSRFProtection = false;
          HostHeaderValidation = false;
        };
      };
    };
    radarr = {
      enable = true;
      group = "media";
      openFirewall = false;
    };
    seerr = {
      enable = true;
      openFirewall = false;
      port = 5055;
    };
    sonarr = {
      enable = true;
      group = "media";
      openFirewall = false;
    };
  };
}
