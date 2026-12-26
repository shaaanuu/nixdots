{ inputs, pkgs, lib, ... }:
{
  environment.systemPackages = [
    inputs.opencode.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;
    user = "ollama";

    environmentVariables = {
      OLLAMA_CONTEXT_LENGTH = "65536";
      OLLAMA_KV_CACHE_TYPE = "q8_0";
      OLLAMA_FLASH_ATTENTION = "1";
    };
  };

  systemd.services.ollama.serviceConfig.DynamicUser = lib.mkForce false;
}
