{
  pkgs,
  lib,
  config,
  ...
}: {
  options.llama-cpp.enable = lib.mkEnableOption "enables llama.cpp (Vulkan) for running local LLMs";
  config = lib.mkIf config.llama-cpp.enable {
    home.packages = [pkgs.llama-cpp-vulkan];
  };
}
