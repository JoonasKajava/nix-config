{den, ...}: {
  den.aspects.opencode = {
    includes = with den.aspects; [
      mcp
      skills
      agent-context
    ];
    homeManager = {pkgs, ...}: let
      default_model = "openai/gpt-6.1-sol";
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

      # home.file.".config/opencode/micode.json".text =
      #   {
      #     agents = {
      #       commander.model = default_model;
      #       brainstormer.model = default_model;
      #       planner.model = default_model;
      #       executor.model = default_model;
      #       implementer.model = default_model;
      #       reviewer.model = default_model;
      #     };
      #   }
      #   |> builtins.toJSON;
    };
  };
}
