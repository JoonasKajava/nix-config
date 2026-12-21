{den, ...}: {
  den.aspects.codex = {
    includes = with den.aspects; [
      mcp
      skills
      agent-context
    ];
    homeManager = {
      programs.codex = {
        enable = true;
        enableMcpIntegration = true;
        mutableSettings = true;
        settings = {
          approval_policy = "on-request";
          approvals_reviewer = "user";
          check_for_update_on_startup = false;
          sandbox_mode = "workspace-write";
          tui.mouse_scroll_speed = 3;
          marketplaces = {
            context7-marketplace = {
              source_type = "git";
              source = "https://github.com/upstash/context7.git";
            };

            mattpocock = {
              source_type = "git";
              source = "https://github.com/mattpocock/skills.git";
            };
          };
        };
      };
    };

    desktop = {
      includes = with den.aspects; [
        codex
      ];
      homeManager = {pkgs, ...}: {
        home.packages = [pkgs.chatgpt];
      };
    };
  };
}
