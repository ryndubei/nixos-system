((nil . ((eval . (setq-local
                  eglot-workspace-configuration
                  `(:nixd
                    (:options
                     (:nixos (:expr ,(concat "(builtins.getFlake (builtins.toString ./.)).nixosConfigurations.\"" (system-name) "\".options")))
                     :nixpkgs (:expr "import (builtins.getFlake (builtins.toString ./.)).inputs.nixpkgs { }"))))))))
