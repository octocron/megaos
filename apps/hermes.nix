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

  #networking.firewall.interfaces."nebula.megaport".allowedTCPPorts = [ 11434 ];
  virtualisation.docker.enable = false;
  services.hermes-agent = {
    enable = true;

    # ── Container options ──────────────────────────────────────────────
    container = {
      enable = true;
      image = "ubuntu:26.04";
      backend = "podman";
      hostUsers = [ "${username}" ];
      extraVolumes = [
        "/home/${username}/projects/hermes:/projects:rw"
        "/var/lib/hermes/.hermes:/hermes-home:rw"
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
        free_response_channels = [
          "1547794898311319673"
        ]; # Channel IDs that do not require @mention
        ignored_channels = [
          "919798584956842084"
        ]; # Channel IDs where bot never responds
        no_thread_channels = [
          "166244573083860992"
        ]; # Channel IDs where bot responds without threading
      };
    };

    # ── Chat (discord/telegram) ───────────────────────────────────────
    extraDependencyGroups = [
      "messaging"
    ];

    # ── Secrets ────────────────────────────────────────────────────────
    environmentFiles = [
      config.sops.secrets."hermes-env".path
      config.sops.templates."hermes-dashboard-env".path
    ];

    # ── Documents ──────────────────────────────────────────────────────
    workingDirectory = "/var/lib/hermes/workspace";

    documents = {
      "AGENTS.md" = ./documents/AGENTS.md;
    };

    hermesHomeFiles = {
      "SOUL.md" = ./documents/SOUL.md;
    };

    # ── MCP Servers ────────────────────────────────────────────────────
    mcpServers = {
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
    };

    # ── Service tuning ─────────────────────────────────────────────────
    addToSystemPackages = true;
    extraArgs = [ "--verbose" ];
    restart = "always";
    restartSec = 5;
  };

  # ── Keep Permissions ───────────────────────────────────────────────
  systemd.services.hermes-acl = {
    description = "Re-apply hermes group ACLs on /var/lib/hermes/.hermes";
    wantedBy = [ "multi-user.target" ];
    before = [ "hermes-agent.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = pkgs.writeShellScript "hermes-acl" ''
        HERMES_HOME="/var/lib/hermes/.hermes"
        SETFACL="${pkgs.acl}/bin/setfacl"
        FIND="${pkgs.findutils}/bin/find"

        if [ -d "$HERMES_HOME" ]; then
          # Grant hermes group read/write access to existing state.
          # X preserves executable permissions and enables directory traversal.
          "$SETFACL" -R -m g:hermes:rwX,m:rwX "$HERMES_HOME"

          # Set default ACLs on every existing directory so newly
          # created files and directories inherit group write access.
          "$FIND" "$HERMES_HOME" -type d -exec \
            "$SETFACL" -m d:g:hermes:rwX,d:m:rwX {} +
        fi
      '';
    };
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
      users = username;
      commands = [
        {
          command = "/run/current-system/sw/bin/podman";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];
}
