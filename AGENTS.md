# Agents working in this repo

This repo holds organization-wide defaults. Nothing here runs the game
or serves a page, so the usual verification is reading, not executing.

## Layer boundary

There is no domain layer. Everything here is either a document, a
template, or a driver script. Knowledge belongs in the documents;
scripts stay thin and do one thing.

## Verify a change

```bash
bash -n scripts/identity-gate.sh      # syntax
./scripts/test-identity-gate.sh       # the gate catches what it claims to
./scripts/identity-gate.sh HEAD~1     # run it against the last commit
```

Run the self-test after any change to the gate. It plants one offence
per case in a throwaway repo and checks that the gate fails. The first
bug it caught was real: the secrets pattern starts with a dash, `grep`
read it as flags, errored out, and the check reported "ok" while a
private key would have gone straight through.

A change to `profile/README.md` is only visible once pushed, on
https://github.com/OpenStrike-CS.

## The rule that matters most here

`scripts/identity-gate.sh` is public. Never write a real name, email or
host into it. The blocked-name pattern arrives through the
`BLOCKED_PATTERN` secret, and the check is skipped when that is unset.
Hardcoding the pattern would publish exactly what the gate exists to
keep out.
