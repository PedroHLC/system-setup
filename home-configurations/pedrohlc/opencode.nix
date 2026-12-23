{
  programs.opencode = {
    enable = true;
    mutableSettings = true;
    context = ../../assets/AGENTS.md;
    settings = {
      providers = {
        maya = {
          package = "@opencode/ai/providers/openai-compatible";
          settings = {
            baseURL = "http://10.100.0.2:11436/v1";
          };
          models = {
            nemochonk-nano-95b = {
              modelID = "nemochonk-nano-95b";
              name = "Mistral 5 Nano M";
              limit = {
                context = 262144;
                output = 0;
              };
              settings = {
                reasoningEffort = "low";
              };
            };
          };
        };
      };
      model = "maya/nemochonk-nano-95b";
    };
  };
}
