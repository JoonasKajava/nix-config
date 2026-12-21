{den, ...}: {
  den.aspects.cli.nushell = {
    includes = with den.aspects; [
      starship
    ];
    nixos = {pkgs, ...}: {
      users.defaultUserShell = pkgs.nushell;
    };
    homeManager = {
      config,
      pkgs,
      lib,
      ...
    }: {
      home.shell.enableNushellIntegration = true;

      programs = {
        carapace = {
          enable = true;
          enableNushellIntegration = true;
        };

        fish = {
          enable = true;
          generateCompletions = true;
          shellInit = ''
            set -p fish_complete_path ${config.xdg.dataHome}/fish/home-manager/generated_completions
          '';
        };

        nix-your-shell.enable = true;

        nushell = let
          plugins = with pkgs.nushellPlugins; [query];
        in {
          enable = true;
          configFile.source = ./config.nu;
          loadSessionVariables = true;
          environmentVariables = {
            CARAPACE_BRIDGES = "fish";
          };
          extraConfig =
            # nushell
            ''
              ${lib.getExe pkgs.fastfetch}

            ''
            + lib.concatStringsSep "\n" (map (p: "plugin add ${lib.getExe p}") plugins);
        };
      };
    };
  };
}
