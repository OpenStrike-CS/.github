# Contributing to OpenStrike CS

Short version: fork, branch, open a pull request. You do not need to be
a member of the organization, and you do not need permission to start.

## Before you write code

Open an issue if the change is more than a fix. Not for approval, but so
nobody else is already halfway through the same thing. For a typo or an
obvious bug, skip straight to the pull request.

## Setting up

Every repository has a `HOW_TO_SETUP.md` with four sections: running
that repo alone, wiring the repos together, the whole stack locally, and
deploying your own instance. The first section is the one you need, and
it is meant to work on a clean clone with one command.

If it does not, that is a bug in the setup doc and we want to hear
about it. A broken first step costs us more contributors than a broken
feature.

## Language

Everything in the repositories is written in English: code, comments,
documentation, commit messages, issues and pull requests. The point is
that nobody hits a wall they cannot read.

Text that players see is different. It lives in the theme, under a
locale, never hardcoded in a component. If your change adds something
visible, add the string to every locale the theme carries.

## Architecture

Each repo has an `ARCHITECTURE.md` with a table saying where a given
kind of code goes. The rule behind the table is that dependencies point
inward: parsing, formatting and rules sit in the middle with no IO, and
sockets, files, the DOM and the engine sit at the edge.

The table names exactly one destination for anything you are likely to
add. If it does not cover your case, say so in the pull request and we
will fix the table.

## Commits

```
<type>: <what changed>
```

Types: `feat`, `fix`, `refactor`, `docs`, `test`, `chore`, `perf`, `ci`.

Explain why in the body if the why is not obvious. Nobody needs a
paragraph on a typo fix.

## Tests

New logic arrives with tests. Rust crates hold above 95% coverage, which
is enforced. For the web repo, the validator and anything that parses or
formats needs unit tests; the end-to-end suites cover the rest.

If you are fixing a bug, write the failing test first. It is the only
proof the bug is gone.

## What CI checks

A reusable workflow runs on every push and pull request. It fails on:

- a commit author email that is not a GitHub noreply address
- a known secret shape, such as a private key or an API token
- Valve game content: `.bsp`, `.wad`, or the asset pack
- any file over 5 MB

The last two matter more than they look. Game content is not ours to
redistribute, and a repo that stays small is a repo people clone.

## Reporting a security issue

Do not open a public issue. See
[SECURITY.md](https://github.com/OpenStrike-CS/.github/blob/main/SECURITY.md).

## Licensing

- `openstrike-clients` and `openstrike-web` are GPL-3.0. The engine and
  client sources we patch are GPL, so the result can only be GPL.
- `openstrike-protocol` is `MIT OR Apache-2.0`.

One inherited restriction worth knowing before you build on this: the
client carries Valve's Half-Life 1 SDK license, which permits
distribution **only for free**. No part of this can be sold, whatever
license sits on top.

By opening a pull request you agree your contribution ships under the
license of the repo it lands in.
