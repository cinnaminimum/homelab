# See full reference at https://devenv.sh/reference/options/
{ config, pkgs, ... }: {
  enterShell = ''
    venv_path="$(ade-install)/bin"
    PATH="''${venv_path}:''${PATH}"

    hello
  '';

  env = {
    ANSIBLE_CONFIG = "${config.devenv.root}/.config/ansible.cfg";
    UV_PYTHON_DOWNLOADS = "never";
    YAMLLINT_CONFIG_FILE = "${config.devenv.root}/.config/yamllint.yml";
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
        entry = ''${pkgs.commitlint.meta.mainProgram} --config "${config.devenv.root}/.config/commitlint.yml" --edit'';
        name = "Commitlint";
        pass_filenames = false;
        stages = [ "commit-msg" ];
      };

      nixfmt.enable = true;

      ruff = {
        enable = true;
        entry = ''${pkgs.ruff.meta.mainProgram} check --config "${config.devenv.root}/.config/ruff.toml" --fix'';
      };

      ruff-format = {
        enable = true;
        entry = ''${pkgs.ruff.meta.mainProgram} format --config "${config.devenv.root}/.config/ruff.toml"'';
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

  packages = with pkgs; [
    shellcheck
  ];

  profiles = {
    development.module = {
      packages = with pkgs; [
        ansible-language-server
        git
        nil
        vscode-langservers-extracted
      ];
    };
  };

  scripts = {
    ade-install = {
      description = "Install ade environment";
      exec = ''
        ${config.languages.python.package.meta.mainProgram} \
          "${config.devenv.root}/scripts/ade-install.py" "$@"
      '';
    };

    build-docs = {
      description = "Build documentation site with antsibull-docs";
      exec = ''
        python "${config.devenv.root}/scripts/build-docs.py" "$@";
      '';
    };

    generate-changelog-fragment = {
      description = "Generate a changelog fragment with antsibull-changelog";
      exec = ''
        python "${config.devenv.root}/scripts/generate-changelog-fragment.py" "$@"
      '';
    };

    release = {
      description = "Release to Ansible Galaxy";
      exec = ''
        python "${config.devenv.root}/script/release.py" "$@"
      '';
    };

    hello = {
      description = "Check tool versions";
      exec = ''
        ${pkgs.bash.meta.mainProgram} scripts/hello.sh "$@"
      '';
    };
  };

  stdenv = pkgs.stdenvNoCC;

  tasks = {
    "build:collection" = {
      description = "Build an Ansible collection artifact that can be published to Ansible Galaxy";
      exec = ''
        ansible-galaxy collection build \
          --force \
          --output-path "${config.devenv.root}/build"
      '';
    };

    "build:docs" = {
      description = "Build documentation";
      exec = ''
        build-docs
      '';
    };

    "changelog:fragment" = {
      description = "Generate a changelog fragment";
      exec = ''
        generate-changelog-fragment
      '';
    };

    "format:ruff" = {
      description = "Format python files with ruff";
      exec = ''
        ${pkgs.ruff.meta.mainProgram} format \
          --config "${config.devenv.root}/.config/ruff.toml"
      '';
    };

    "format:rumdl" = {
      description = "Format markdown files with rumdl";
      exec = ''
        ${pkgs.rumdl.meta.mainProgram} fmt
      '';
    };

    "format:tombi" = {
      description = "Format toml files with tombi";
      exec = ''
        ${pkgs.tombi.meta.mainProgram} format
      '';
    };

    "format:check:ruff" = {
      description = "Check formatting of python files with ruff";
      exec = ''
        ${pkgs.ruff.meta.mainProgram} format \
          --check \
          --config "${config.devenv.root}/.config/ruff.toml"
      '';
    };

    "format:check:rumdl" = {
      description = "Check formatting of markdown files with rumdl";
      exec = ''
        ${pkgs.rumdl.meta.mainProgram} fmt \
          --check
      '';
    };

    "format:check:tombi" = {
      description = "Check formatting of toml files with tombi";
      exec = ''
        ${pkgs.tombi.meta.mainProgram} format \
          --check
      '';
    };

    "lint:ansible" = {
      description = "Lint ansible files with ansible-lint";
      exec = ''
        ansible-lint
      '';
    };

    "lint:changelog:basic" = {
      description = "Check changelog fragments for syntax errors";
      exec = ''
        antsibull-changelog lint
      '';
    };

    "lint:changelog:yaml" = {
      description = "Check syntax of changelogs/changelog.yaml file";
      exec = ''
        antsibull-changelog lint-changelog-yaml "${config.devenv.root}/changelogs/changelog.yaml"
      '';
    };

    "lint:docs" = {
      description = "Run antsibull-docs linter";
      exec = ''
        antsibull-docs lint-collection-docs \
          --check-extra-docs-refs \
          --plugin-docs \
          --skip-rstcheck \
          .
      '';
    };

    "lint:ruff" = {
      description = "Lint python files with ruff";
      exec = ''
        ${pkgs.ruff.meta.mainProgram} check \
          --config "${config.devenv.root}/.config/ruff.toml"
      '';
    };

    "lint:rumdl" = {
      description = "Lint markdown files with rumdl";
      exec = ''
        ${pkgs.rumdl.meta.mainProgram} check
      '';
    };

    "lint:tombi" = {
      description = "Lint toml files with tombi";
      exec = ''
        ${pkgs.tombi.meta.mainProgram} lint
      '';
    };

    "lint:ty" = {
      description = "Type-check python files with ty";
      exec = ''
        ${pkgs.ty.meta.mainProgram} check
      '';
    };

    "release:all" = {
      description = "Release a new version";
      exec = ''
        release
      '';
    };

    "test:sanity" = {
      before = [ "devenv:enterTest" ];
      description = "Run ansible sanity tests";
      exec = ''
        ansible-test sanity \
          --python ${config.languages.python.package.pythonVersion}
      '';
    };

    "test:units" = {
      before = [ "devenv:enterTest" ];
      description = "Run ansible unit tests";
      exec = ''
        ansible-test units \
          --python ${config.languages.python.package.pythonVersion} \
          --venv
      '';
    };
  };
}
