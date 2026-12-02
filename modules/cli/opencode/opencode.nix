{den, ...}: {
  den.aspects.opencode = {
    includes = with den.aspects; [
      mcp
      skills
      agent-context
    ];
    homeManager = let
      default_model = "openai/gpt-6.2-sol";
    in {
      programs.opencode = {
        enableMcpIntegration = true;
        enable = true;
        settings =
          (
            builtins.readFile ./opencode-config.jsonc
            |> builtins.fromJSON
          )
          // {
            autoupdate = false;
            plugin = [];
            model = default_model;
          };

        agents.brainstorming = ./brainstorming.md;
      };
    };

    desktop = {
      includes = with den.aspects; [
        opencode
      ];
      homeManager = {pkgs, ...}: {
        home.packages = [pkgs.opencode-desktop];
      };
    };
  };
}
