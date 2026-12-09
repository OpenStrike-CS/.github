<p align="center">
  <img src="https://raw.githubusercontent.com/OpenStrike-CS/.github/main/profile/logo-wide.png" width="460" alt="OpenStrike CS">
</p>

<p align="center">
  <b>Self-hosted, hardened, anonymous, encrypted Counter-Strike 1.6.</b>
</p>

<p align="center">
  <a href="https://openstrikecs.com"><img src="https://img.shields.io/badge/play-openstrikecs.com-2f81f7?style=for-the-badge&logo=counter-strike&logoColor=white" alt="Play online"></a>
  <img src="https://img.shields.io/badge/license-GPLv3-3b82f6?style=for-the-badge" alt="GPLv3">
  <img src="https://img.shields.io/badge/browser%20%2B%20native-macOS%20·%20Linux%20·%20Windows-1f2937?style=for-the-badge" alt="Platforms">
</p>

It plays in the browser over WebAssembly and runs native on macOS, Linux and
Windows, and you host the whole stack yourself. The game server, the public API
and the infra are open and hardened, the client reaches them over TLS, and
players join under a throwaway identity with no account and no tracking.

## Play now

Open [openstrikecs.com](https://openstrikecs.com) and hit **Jugar**. The game
loads in the browser. Nothing to install.

Prefer the native client? Build it for your platform from
[openstrike-clients](https://github.com/OpenStrike-CS/openstrike-clients).

## Repositories

| Repo | What's in it |
|------|--------------|
| [openstrike-web](https://github.com/OpenStrike-CS/openstrike-web) | Landing page, browser client and themes. Start here. |
| [openstrike-clients](https://github.com/OpenStrike-CS/openstrike-clients) | Native macOS, Linux and Windows builds, plus the WebAssembly target, from one patch set. |
| [openstrike-server](https://github.com/OpenStrike-CS/openstrike-server) | Game server, public API and the infra that runs it. |

## Want to help?

`openstrike-web` is the front door. Clone it, run one command, and the site
comes up against a mock API. No game server, no 300 MB asset pack, no Docker.
If you read HTML and JavaScript you can fix something today.

Start with [CONTRIBUTING.md](https://github.com/OpenStrike-CS/.github/blob/main/CONTRIBUTING.md). It is short.

## What we do not ship

No game content. Counter-Strike assets belong to Valve, and you need to own the
game to play. The code is ours and free. The content is not ours to give.
