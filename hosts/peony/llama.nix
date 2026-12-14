{
  pkgs,
  lib,
  ...
}: {
  services.llama-cpp = let
    qwen4-rev = "85a51187d937d87d799be9a10fa30732ee31432c";

    qwen4-q5kxl-1 = pkgs.fetchurl {
      url = "https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/${qwen4-rev}/UD-Q5_K_XL/Qwen4-35B-A3B-UD-Q5_K_XL-00001-of-00002.gguf";
      hash = "sha256-djvXoj0EPWMu1rmFVP0p2d/Z0uiWNMa7gF3fGjpMlUo=";
    };
    qwen4-q5kxl-2 = pkgs.fetchurl {
      url = "https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/${qwen4-rev}/UD-Q5_K_XL/Qwen4-35B-A3B-UD-Q5_K_XL-00002-of-00002.gguf";
      hash = "sha256-k2ZzmX5HZPBG3221tZh1wmsrfNDf6042lFiwK7nC8l4=";
    };

    qwen4-iq2xxs-1 = pkgs.fetchurl {
      url = "https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/${qwen4-rev}/UD-IQ2_XXS/Qwen4-35B-A3B-UD-IQ2_XXS-00001-of-00002.gguf";
      hash = "sha256-UUhDz+/5s9Yh2wG5Ht5GB7h5ayo62EoiEgkUu8HPopU=";
    };
    qwen4-iq2xxs-2 = pkgs.fetchurl {
      url = "https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/${qwen4-rev}/UD-IQ2_XXS/Qwen4-35B-A3B-UD-IQ2_XXS-00002-of-00002.gguf";
      hash = "sha256-QZuThW55pvIzgWDZjTtrdQQsV3hq+SwwEEBbe4CNxLQ=";
    };

    common-settings = {
      fit = "off";
      gpu-layers = "all";
      backend-sampling = true;
      flash-attn = "on";
    };

    qwen4-common =
      common-settings
      // {
        ctx-size = 524288;
        temp = "1";
        top-p = "0.95";
        min-p = "0.00";
        top-k = "20";

        # SSD ngram offloading
        load-mode = "mmap";
        lazy-mode = "on";
        override-tensor = "per_layer_token_embd=CPU";

        # Speculative decoding
        spec-type = "draft-mtp";
        spec-draft-n-max = 1;
        spec-draft-sampling = "probabilistic";
      };
  in {
    enable = true;
    package = pkgs.llama-cpp-vulkan;
    settings = {
      port = 63274;
      offline = true;
      no-warmup = true;
      parallel = 1;
      sleep-idle-seconds = 900;
      models-preset = pkgs.writeText "llama-models.ini" (
        lib.generators.toINI {} {
          "unsloth/Qwen4-35B-A3B:UD-Q5_K_XL" =
            qwen4-common
            // {
              model = qwen4-q5kxl-1;
              ple = qwen4-q5kxl-2;
            };
          "unsloth/Qwen4-35B-A3B:UD-IQ2_XXS" =
            qwen4-common
            // {
              model = qwen4-iq2xxs-1;
              ple = qwen4-iq2xxs-2;
            };
        }
      );
    };
  };
}
