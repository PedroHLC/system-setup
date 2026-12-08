{ caveman, ... }:
{
  programs.codex = {
    enable = true;
    mutableSettings = true;
    skills.caveman = caveman + /skills/caveman;
    context = ''
      Use the $caveman skill by default in every session, unless the user asks to stop.
    '';
  };
}
