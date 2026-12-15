# Development

The development (and CI) environment is managed with [devenv](https://devenv.sh).

## Testing

Use `devenv test` to run _most_ (sanity and units) tests. See below for information about running
[integration tests](#integration-tests).

### Integration tests

**Integration tests are destructive (do not run them in a development or production environment).**

Integration tests are not included in the regular testing workflow due to their requirements (namely
systemd, which does not typically run in OCI containers). The recommended approach is to run them in
a dedicated test environment (e.g. throwaway debian VM) with `ansible-test integration --target
ssh:user@testhost,python=3.xx`. Note that specifying the python interpreter version of the host is
required.

## Debugging

Attaching a debugger to unit tests can be tricky due to multiple processes being involved.  A
strategy that has been successful is to call pytest directly and limit subprocesses:

```bash
pytest -n 0 tests/unit/test_foo.py
```

## Adding new content

New content can be scaffolded with `ansible-creator`.

### Adding a new role

A new role can be scaffolded by running:

```bash
ansible-creator add resource role role_name
```

## Releasing a new version

Use `devenv tasks run release` to release a new version. This will pull the version number from
`galaxy.yml`, which must be updated manually.
