{
  config,
  pkgs,
  username,
  ...
}:
{
  sops = {
    secrets = {
      "hermes-env" = { };
      "hermes-dashboard-username" = { };
      "hermes-dashboard-password" = { };
      "hermes-dashboard-secret" = { };
    };

    templates."hermes-dashboard-env" = {
      content = ''
        HERMES_DASHBOARD_BASIC_AUTH_USERNAME=${config.sops.placeholder."hermes-dashboard-username"}
        HERMES_DASHBOARD_BASIC_AUTH_PASSWORD=${config.sops.placeholder."hermes-dashboard-password"}
        HERMES_DASHBOARD_BASIC_AUTH_SECRET=${config.sops.placeholder."hermes-dashboard-secret"}
      '';
    };
  };

  virtualisation.docker.enable = false;
  services.hermes-agent = {
    enable = true;
    user = "hermes";
    group = "hermes";
    createUser = true;

    # ── Packages ───────────────────────────────────────────────────────
    extraPackages = with pkgs; [
      libopus
      ffmpeg
      binutils
    ];

    # ── Container options ──────────────────────────────────────────────
    container = {
      enable = true;
      image = "ubuntu:26.04";
      backend = "podman";
      hostUsers = [ "${username}" ];
      extraOptions = [
        "--env=LD_LIBRARY_PATH=${pkgs.libopus}/lib"
      ];
      extraVolumes = [
        "/home/${username}/projects/hermes:/projects:rw"
        "/var/lib/hermes/.hermes:/hermes-home:rw"
        "/run/podman/podman.sock:/run/podman/podman.sock"
      ];
    };

    # ── Model ──────────────────────────────────────────────────────────
    settings = {
      model = {
        provider = "custom";
        base_url = "https://strata.megaport.cc/v1";
        default = "qwen3.8-flash-next-iq3_xxs";
        api_key = "\${STRATA_API_KEY}";
      };

      fallback_providers = [
        {
          provider = "openrouter";
          base_url = "https://openrouter.ai/api/v1";
          default = "deepseek/deepseek-v4-flash";
        }
      ];

      memory.provider = "mnemosyne";
      dashboard.sessions = "legacy";
      web.search_backend = "searxng";
      toolsets = [ "all" ];
      max_turns = 100;
      terminal = {
        backend = "local";
        cwd = ".";
        timeout = 180;
      };
      compression = {
        enabled = true;
        threshold = 0.85;
        summary_model = "google/gemini-3.8-flash-preview";
      };
      memory = {
        memory_enabled = true;
        user_profile_enabled = true;
      };
      display = {
        compact = false;
        personality = "kawaii";
      };
      agent = {
        max_turns = 60;
        verbose = false;
      };

      # INFO: Discord Gateway
      discord = {
        require_mention = true; # Require @mention in server channels
        thread_require_mention = false; # require @mention in threads too
        auto_thread = true; # Auto-create threads on @mention
        reactions = true; # Add emoji reactions during processing
        voice_channel_inactivity_timeout_seconds = 0; # 0 stays until /voice leave
        voice_playback_timeout_seconds = 120;

        # INFO: Channel IDs that do not require @mention
        free_response_channels = [
          "1547794898311319673" # maya
        ];
        # INFO: Channel IDs where bot never responds
        ignored_channels = [
          "919798584956842084" # gitlab
        ];
        # INFO: Channel IDs where bot responds without threading
        no_thread_channels = [
          "166244573083860992" # general
        ];
      };

      stt = {
        enabled = true;
        provider = "openai";
        language = "en";
        openai = {
          model = "base.en";
          base_url = "https://stt.megaport.cc/v1";
          api_key = "local";
        };
      };

      tts = {
        provider = "openai";
        openai = {
          model = "kokoro";
          voice = "af_aoede";
          base_url = "https://tts.megaport.cc/v1";
          api_key = "local";
        };
      };
    };

    # ── Chat (discord/telegram) ───────────────────────────────────────
    extraDependencyGroups = [
      "messaging"
    ];

    # ── Environment ───────────────────────────────────────────────────
    environment = {
      SEARXNG_URL = "https://searxng.megaport.cc";
    };

    # ── Secrets ────────────────────────────────────────────────────────
    environmentFiles = [
      config.sops.secrets."hermes-env".path
      config.sops.templates."hermes-dashboard-env".path
    ];

    # ── Documents ──────────────────────────────────────────────────────
    workingDirectory = "/var/lib/hermes/workspace";

    # NOTE: For Context
    documents = {
      "AGENTS.md" = ./documents/AGENTS.md;
    };

    # NOTE: Needed at runtime
    hermesHomeFiles = {
      "SOUL.md" = ./documents/SOUL.md;
    };

    # ── MCP Servers ────────────────────────────────────────────────────
    mcpServers = {
      docker = {
        command = "uvx";
        args = [
          "-y"
          "mcp-server-docker"
        ];
        env.DOCKER_HOST = "unix:///run/podman/podman.sock";
      };

      filesystem = {
        command = "npx";
        args = [
          "-y"
          "@modelcontextprotocol/server-filesystem"
          "/data/workspace"
        ];
      };

      github = {
        command = "npx";
        args = [
          "-y"
          "@modelcontextprotocol/server-github"
        ];
        env.GITHUB_PERSONAL_ACCESS_TOKEN = "\${GITHUB_TOKEN}";
      };

      # NOTE: run once: podman exec -it hermes-agent hermes mcp add gitlab --url https://gitlab.com/api/v4/mcp --auth oauth
      gitlab = {
        url = "https://gitlab.com/api/v4/mcp";
        auth = "oauth";
      };

      mnemosyne = {
        command = "uvx";
        args = [
          "mnemosyne"
          "mcp"
        ];
      };

      "time-timezone" = {
        command = "uvx";
        args = [
          "mcp-server-time"
          "--local-timezone=America/New_York"
        ];
      };

      wikipedia = {
        command = "uvx";
        args = [ "wikipedia-mcp" ];
      };
    };

    # ── Service tuning ─────────────────────────────────────────────────
    addToSystemPackages = true;
    extraArgs = [ "--verbose" ];
    restart = "always";
    restartSec = 5;
  };

  # ── hermes serve (dashboard/desktop backend) ─────────────────────────────
  systemd.services.hermes-serve = {
    description = "Hermes Agent Dashboard (hermes serve)";
    after = [ "hermes-agent.service" ];
    requires = [ "hermes-agent.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.podman}/bin/podman exec hermes-agent /data/current-package/bin/hermes serve --host 0.0.0.0 --port 9119";
      Restart = "always";
      RestartSec = 10;
    };
  };

  # ── Security tuning ─────────────────────────────────────────────────
  security.sudo.extraRules = [
    {
      users = [ username ];
      commands = [
        {
          command = "/run/current-system/sw/bin/podman";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];
}
