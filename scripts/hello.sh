#!/usr/bin/env bash

devenv --version

printf "ade %s\n" "$(ade --version)"
ansible --version 2> /dev/null
ansible-lint --version
printf "antsibull-changelog %s\n" "$(antsibull-changelog --version)"
printf "antsibull-docs %s\n" "$(antsibull-docs --version)"
commitlint --version
git --version
nil --version
nixfmt --version
prek --version
pytest --version
python --version
ruff --version
rumdl --version
tombi --version
ty --version
