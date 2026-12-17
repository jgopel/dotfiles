{
  den,
  inputs,
  lib,
  repoRoot,
  ...
}:

let
  localSkills = lib.mapAttrs' (name: _: {
    name = "agents/skills/${name}";
    value.source = repoRoot + "/agents/skills/${name}";
  }) (lib.filterAttrs (_: type: type == "directory") (builtins.readDir (repoRoot + /agents/skills)));
in
{
  den.aspects.agents = {
    includes = [
      den.aspects.amp
      den.aspects.antigravity-cli
      den.aspects.claude-code
      den.aspects.codex
    ];

    homeManager.xdg.configFile = {
      "agents/skills/ask-questions-if-underspecified".source =
        "${inputs.trailofbits-skills}/plugins/ask-questions-if-underspecified/skills/ask-questions-if-underspecified";
      "agents/skills/brainstorming".source = "${inputs.superpowers}/skills/brainstorming";
      "agents/skills/socratic-tutor".source = "${inputs.janestreet-agent-skills}/socratic-tutor";
      "agents/skills/systematic-debugging".source = "${inputs.superpowers}/skills/systematic-debugging";
    }
    // localSkills;

    desktop.hmLinux = { pkgs, ... }: {
      home.packages = [ inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.amp-desktop ];
    };
  };
}
