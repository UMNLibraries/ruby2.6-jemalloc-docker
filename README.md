# ruby2.6-jemalloc-docker

Build a container running the latest 2.6.x Ruby version, with jemalloc.
Supported architectures are `linux/amd64` and `linux/arm64`.

## Overview

This repository provides a Docker build based on
`debian:bookworm-slim` that compiles:

- **OpenSSL 1.1.1w** – Ruby 2.6 requires OpenSSL 1.1.x; Debian's current stable
  ships OpenSSL 3, so OpenSSL 1.1.1 is built from source.
- **jemalloc 5.4.0** – linked into Ruby at compile time via `--with-jemalloc`
  for improved memory performance.
- **Ruby 2.6.10** – the latest 2.6.x release, compiled from source against the
  above libraries.

## Workflows

### `release-please`

[rp]: https://github.com/marketplace/actions/release-please-action

The `release-please` workflow is triggered on pushes to the `main` branch. It
invokes the [release-please GitHub Action][rp] which creates or updates
`CHANGELOG.md` and a release PR based on the contents of the latest commits.

[cc]: https://www.conventionalcommits.org/en/v1.0.0/
[gl]: https://github.com/jorisroovers/gitlint
[pc]: https://pre-commit.com/

For `release-please` to function correctly, it is necessary to use [conventional
commits][cc]. This is loosely enforced by the [`gitlint`][gl] tool and the
[`pre-commit`][pc] hook in this repo.

When the release PR is merged, a new version tag is created, which triggers the
`deploy` workflow.

### `deploy`

[cr]: https://github.com/UMNLibraries/ruby2.6-jemalloc-docker/pkgs/container/ruby2.6-jemalloc

The `deploy` workflow is triggered on version tags matching `v*.*.*`. It builds
a multi-architecture (`linux/amd64`+`linux/arm64`) docker image, tags it with
the current versions, and pushes it to the [GitHub container registry][cr] for
this repo.

## Resources

* <https://engineering.binti.com/jemalloc-with-ruby-and-docker/>
* <https://www.carmenhchung.com/how-we-halved-memory-with-jemalloc>
* <https://jamesdoesdigital.com/articles/jemalloc-reduce-rails-memory/>
* <https://www.conventionalcommits.org/en/v1.0.0/>
* <https://github.com/jorisroovers/gitlint>
* <https://pre-commit.com/>
