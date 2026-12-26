{ inputs, pkgs, ... }:

{
  environment.systemPackages = [
    inputs.opencode.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
