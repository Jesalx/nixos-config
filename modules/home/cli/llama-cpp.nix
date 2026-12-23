{
  pkgs,
  lib,
  config,
  ...
}: {
  options.llama-cpp.enable = lib.mkEnableOption "enables llama.cpp (Vulkan) for running local LLMs";
  config = lib.mkIf config.llama-cpp.enable {
    home.packages = [pkgs.llama-cpp-vulkan];

    # Qwen4-35B-A3B on Unsloth's UD-Q4_K_XL: Qwen's recommended thinking-mode sampling,
    # 256K context with 8-bit KV cache, one slot. MTP is omitted on purpose (no gain on
    # Vulkan, slower prefill). The BF16 engram table (41 GB) is downloaded by hand into
    # the data dir and replaces the bundled IQ4_NL one via --ple; it is read from disk
    # on demand, so it costs disk space, not VRAM.
    # Download URL (verify against the sha256 listed by the Hugging Face API):
    # https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/engram/Qwen4-35B-A3B-engram-BF16.gguf_file
    home.shellAliases.qwen = lib.concatStringsSep " " [
      "llama-server"
      "-hf unsloth/Qwen4-35B-A3B-GGUF:UD-Q4_K_XL"
      "--ple ${config.xdg.dataHome}/llama.cpp/Qwen4-35B-A3B-engram-BF16.gguf_file"
      "--no-mmproj"
      "--port 9931"
      "-np 1"
      "-c 262144"
      "-ctk q8_0 -ctv q8_0"
      "--temp 1.0 --top-k 20 --min-p 0"
    ];
  };
}
