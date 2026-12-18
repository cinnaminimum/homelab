"""Install ade environment."""

from argparse import ArgumentParser
from pathlib import Path
from subprocess import run
from sys import argv, executable, stderr, stdin
from typing import Final


VENV_NAME: Final = ".venv"


def main(args: list[str]) -> None:
    """Script main entrypoint.

    Args:
        args: Arguments to parse

    The galaxy.yml file is copied before setup and re-written after as a workaround for ade always
    inserting `build_ignore` even though it breaks builds that use `manifest`.  Prints the path to
    the created venv to STDOUT.
    """
    parser = ArgumentParser(prog="ade-install", description="Install ade environment")
    parser.add_argument("-f", "--force", action="store_true")

    parsed = parser.parse_args(args)

    venv_path = Path(VENV_NAME)

    if parsed.force or not venv_path.is_dir():
        galaxy_file = Path("galaxy.yml")
        galaxy_text = galaxy_file.read_text()

        # fmt: off
        args = [
            "uv", "run",
            "--",
            "ade", "install",
            "--editable",
            "--isolation-mode", "restrictive",
            "--venv", VENV_NAME,
        ]
        # fmt: on

        # Ade complains when specifying python and venv exists.
        if not venv_path.exists():
            args.extend(["--python", executable])

        args.append(".[dev]")

        try:
            run(args, check=True, stderr=stderr, stdin=stdin, stdout=stderr)

        finally:
            galaxy_file.write_text(galaxy_text)

    print(venv_path.absolute())


if __name__ == "__main__":
    main(argv[1:])
