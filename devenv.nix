# See full reference at https://devenv.sh/reference/options/
{ config, pkgs, ... }: {
  enterShell = ''
    venv_path="$(ade-install)/bin"
    PATH="''${venv_path}:''${PATH}"
  '';

  env = {
    ANSIBLE_CONFIG = ".config/ansible.cfg";
    UV_PYTHON_DOWNLOADS = "never";
    YAMLLINT_CONFIG_FILE = ".config/yamllint.yml";
  };

  git-hooks = {
    configPath = ".config/pre-commit.yml";

    enabledPackages = with pkgs; [
      commitlint
      nixfmt
      ruff
      rumdl
      tombi
    ];

    hooks = {
      ansible-lint = {
        enable = true;
        entry = "ansible-lint";
        package = null;
      };

      commitlint = {
        enable = true;
        entry = "${pkgs.commitlint.meta.mainProgram} --config .config/commitlint.yml --edit";
        name = "Commitlint";
        pass_filenames = false;
        stages = [ "commit-msg" ];
      };

      nixfmt.enable = true;

      ruff = {
        enable = true;
        entry = "${pkgs.ruff.meta.mainProgram} check --fix --config .config/ruff.toml";
      };

      ruff-format = {
        enable = true;
        entry = "${pkgs.ruff.meta.mainProgram} format --config .config/ruff.toml";
      };

      rumdl.enable = true;

      tombi-format = {
        enable = true;
        entry = "${pkgs.tombi.meta.mainProgram} format";
        name = "Tombi format";
        types = [ "toml" ];
      };

      tombi-lint = {
        enable = true;
        entry = "${pkgs.tombi.meta.mainProgram} lint";
        name = "Tombi lint";
        types = [ "toml" ];
      };

      ty.enable = true;
    };
  };

  languages.python = {
    enable = true;

    lsp.package = pkgs.ty;

    uv = {
      enable = true;
      sync.enable = true;
    };
  };

  profiles = {
    development.module = {
      packages = with pkgs; [
        ansible-language-server
        bitwarden-cli
        git
        nil
        vscode-langservers-extracted
      ];
    };
  };

  scripts = {
    ade-install = {
      description = "Install ade environment";
      exec = ./scripts/ade-install.py;
      package = config.languages.python.package;
    };
  };

  stdenv = pkgs.stdenvNoCC;

  tasks = {
    "build:collection" = {
      description = "Build an Ansible collection artifact that can be published to Ansible Galaxy";
      exec = "ansible-galaxy collection build --output-path build --force";
    };

    "build:docs" = {
      description = "Build documentation";
      exec = "python scripts/build-docs.py";
    };

    "changelog:fragment" = {
      description = "Generate a changelog fragment";
      exec = "python scripts/generate-changelog-fragment.py";
    };

    "format:ruff" = {
      description = "Format python files with ruff";
      exec = "${pkgs.ruff.meta.mainProgram} format --config .config/ruff.toml";
    };

    "format:rumdl" = {
      description = "Format markdown files with rumdl";
      exec = "${pkgs.rumdl.meta.mainProgram} fmt";
    };

    "format:tombi" = {
      description = "Format toml files with tombi";
      exec = "${pkgs.tombi.meta.mainProgram} format";
    };

    "format:check:ruff" = {
      description = "Check formatting of python files with ruff";
      exec = "${pkgs.ruff.meta.mainProgram} format --check --config .config/ruff.toml";
    };

    "format:check:rumdl" = {
      description = "Check formatting of markdown files with rumdl";
      exec = "${pkgs.rumdl.meta.mainProgram} fmt --check";
    };

    "format:check:tombi" = {
      description = "Check formatting of toml files with tombi";
      exec = "${pkgs.tombi.meta.mainProgram} format --check";
    };

    "lint:ansible" = {
      description = "Lint ansible files with ansible-lint";
      exec = "ansible-lint";
    };

    "lint:changelog:basic" = {
      description = "Check changelog fragments for syntax errors";
      exec = "antsibull-changelog lint";
    };

    "lint:changelog:yaml" = {
      description = "Check syntax of changelogs/changelog.yaml file";
      exec = "antsibull-changelog lint-changelog-yaml changelogs/changelog.yaml";
    };

    "lint:docs" = {
      description = "Run antsibull-docs linter";
      exec = "antsibull-docs lint-collection-docs --plugin-docs --check-extra-docs-refs --skip-rstcheck .";
    };

    "lint:ruff" = {
      description = "Lint python files with ruff";
      exec = "${pkgs.ruff.meta.mainProgram} check --config .config/ruff.toml";
    };

    "lint:rumdl" = {
      description = "Lint markdown files with rumdl";
      exec = "${pkgs.rumdl.meta.mainProgram} check";
    };

    "lint:tombi" = {
      description = "Lint toml files with tombi";
      exec = "${pkgs.tombi.meta.mainProgram} lint";
    };

    "lint:ty" = {
      description = "Type-check python files with ty";
      exec = "${pkgs.ty.meta.mainProgram} check";
    };

    "release:all" = {
      description = "Release a new version";
      exec = "python scripts/release.py";
    };

    "test:sanity" = {
      before = [ "devenv:enterTest" ];
      description = "Run ansible sanity tests";
      exec = "ansible-test sanity --python ${config.languages.python.package.pythonVersion}";
    };

    "test:units" = {
      before = [ "devenv:enterTest" ];
      description = "Run ansible unit tests";
      exec = "ansible-test units --python ${config.languages.python.package.pythonVersion} --venv";
    };
  };
}
