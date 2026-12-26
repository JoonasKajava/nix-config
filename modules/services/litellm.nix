{den, ...}: {
  den.aspects.litellm = {
    includes = [
      den.aspects.caddy
      den.aspects.sops
    ];
    backup = {config, ...}: {
      patterns = [
        "+ ${config.services.litellm.stateDir}"
      ];
    };
    nixos = {
      config,
      pkgs,
      ...
    }: let
      port = 4000;
      dbPort = 39645;
      host = "litellm.joonaskajava.com";
      stateDir = "/var/lib/litellm";
    in {
      services.caddy = {
        enable = true;
        virtualHosts = {
          ${host}.extraConfig = ''
            reverse_proxy http://127.0.0.1:${toString port}
            import cloudflare
          '';
        };
      };

      sops = {
        secrets = {
          litellm-db-password = {};
          litellm-master-key = {};
          litellm-salt-key = {};
        };
        templates = {
          "litellm-db-env" = {
            content = ''
              POSTGRES_USER=litellm
              POSTGRES_PASSWORD=${config.sops.placeholder."litellm-db-password"}
              POSTGRES_DB=litellm
            '';
          };

          "litellm-env" = {
            restartUnits = ["docker-litellm.service"];
            content = ''
              LITELLM_MASTER_KEY=${config.sops.placeholder."litellm-master-key"}
              LITELLM_SALT_KEY=${config.sops.placeholder."litellm-salt-key"}
              DATABASE_URL=postgresql://litellm:${config.sops.placeholder."litellm-db-password"}@localhost:${toString dbPort}/litellm
              STORE_MODEL_IN_DB=True
            '';
          };
        };
      };

      virtualisation = {
        oci-containers = {
          containers = {
            litellm = {
              image = "docker.litellm.ai/berriai/litellm:1.115.1@sha256:77a5829661ef3bcf03ba661ce9e59668ceaab6e1d1dc6dc52b14811209c43110";
              dependsOn = ["litellm-db"];
              # ports = ["127.0.0.1:${toString port}:4000/tcp"];
              environmentFiles = [config.sops.templates."litellm-env".path];
              autoStart = true;
              extraOptions = ["--network=host"];
            };
            litellm-db = {
              image = "postgres:16@sha256:8c56a5f8982cf54400049fdfa1887ac6c3894f9a3c2e1c96646a69a7b9751084";
              ports = ["127.0.0.1:${toString dbPort}:5432/tcp"];
              environmentFiles = [config.sops.templates."litellm-db-env".path];
              volumes = [
                "${stateDir}/db-data:/var/lib/postgresql/data:rw"
              ];
              autoStart = true;
            };
          };
        };
      };
    };
  };
}
