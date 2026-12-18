"""Create a changelog fragment stub at changelogs/fragments/."""

from pathlib import Path
from subprocess import run
from time import time


CONTENT = """
# https://docs.ansible.com/projects/ansible/devel/community/development_process.html#changelogs-how-to
#
# https://docs.ansible.com/projects/antsibull-changelog/changelogs/#changelog-fragment-categories
#
# The full list of release categories is:
#
# - release_summary
# - breaking_changes
# - major_changes
# - minor_changes
# - removed_features
# - deprecated_features
# - security_fixes
# - bugfixes
# - known_issues
# - trivial
#
# When writing a changelog entry, use the following format:
#
# - scope - description starting with a lowercase letter and ending with a
# period at the very end. Multiple sentences are allowed
# (https://github.com/reference/to/an/issue or, if there is no issue, reference
# to a pull request itself).
"""


def main():
    """Entry point for script execution."""
    process = run(["git", "branch", "--show-current"], check=True, capture_output=True, text=True)
    filename = f"{int(time())}_{process.stdout.rstrip()}.yml"
    path = Path("changelogs", "fragments", filename)
    path.write_text(CONTENT.lstrip())
    print(path)


if __name__ == "__main__":
    main()
