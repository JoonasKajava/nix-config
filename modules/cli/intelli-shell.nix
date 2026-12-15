{
  den.aspects.intelli-shell = {
    nixos = {
      sops.secrets."openai-api" = {
        owner = "joonas";
      };
    };
    homeManager = {
      pkgs,
      osConfig,
      ...
    }: {
      programs.intelli-shell = {
        enable = true;
        enableNushellIntegration = true;

        package = pkgs.writeShellApplication {
          name = "intelli-shell";
          runtimeInputs = [pkgs.coreutils];
          text = ''
            OPENAI_API_KEY="$(cat ${osConfig.sops.secrets.openai-api.path})"

            export OPENAI_API_KEY
            exec ${pkgs.intelli-shell}/bin/intelli-shell "$@"
          '';
        };

        settings = {
          check_updates = false;
          ai = {
            enabled = true;
            catalog.main = {
              provider = "openai";
              model = "chat-latest";
            };
          };
        };
      };
    };
  };
}
