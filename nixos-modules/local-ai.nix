{ pkgs, ssot, lib, config, ... }@args: with ssot.machines.desktop.vpn;

let
  proxyAddr = config.services.lazy-proxy.targetAddr;
  group = "agents";
in
{
  # Llama-Cpp
  services.llama-cpp = {
    enable = true;
    package = pkgs.llama-cpp-vulkan;
    settings = {
      host = proxyAddr;
      port = llamaCppPort;
      model = "${config.users.users.llama-cpp.home}/models/Qwen3.5-35B-A3B-Q3_K_S.gguf";
    };
  };

  # User-based Llama-Cpp home
  users.users.llama-cpp = {
    home = "/var/lib/llama-cpp";
    isSystemUser = true;
    inherit group;
  };
  systemd.services.llama-cpp = {
    serviceConfig = {
      DynamicUser = lib.mkForce false;
      PrivateUsers = lib.mkForce false;
      RestrictNamespaces = lib.mkForce false;
      User = "llama-cpp";
      Group = group;
      WorkingDirectory = config.users.users.llama-cpp.home;
      StateDirectory = [ "llama-cpp" ];
    };
  };

  # Systemd lazy-activated sockets
  imports = [ ./lazy-proxy.nix ];

  services.lazy-proxy = {
    enable = true;

    bindIPv4 = v4;
    bindIPv6 = v6;

    proxies = {
      llama-cpp.port = llamaCppPort;
    };
  };

  # Persistence
  environment.persistence."/var/residues".directories = [
    "/var/lib/llama-cpp"
    "/var/lib/ollama"
  ];
}
