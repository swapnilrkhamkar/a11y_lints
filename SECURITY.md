# Security policy

## Supported versions

Security fixes are released for the latest minor version.

## Reporting a vulnerability

Please report vulnerabilities privately, through GitHub's **Report a
vulnerability** button on the repository's **Security** tab, rather than in a
public issue. Confirmed vulnerabilities are fixed before any other work.

## Threat model

An analyzer plugin runs inside the Dart Analysis Server of every developer who
enables it, with that developer's permissions, on every file they open. A
compromised or careless plugin could read source code, credentials or files,
or reach the network. This plugin is designed so that it can't:

- **No I/O.** It is a pure function of the syntax tree that the analysis server
  passes in. It doesn't import `dart:io`, `dart:ffi`, `dart:isolate` or any
  networking package, and never prints. `test/security_test.dart` fails the
  build if any of that changes.
- **A minimal supply chain.** Its only runtime dependencies are
  `analysis_server_plugin`, `analyzer` and `analyzer_plugin`, all published
  by the Dart team, each bounded to one major version. The security test
  fails if another dependency is added.
- **Contained failures.** Errors inside rules and fixes are contained, so a
  crafted source file can't use a plugin bug to stop analysis.
- **No regular-expression backtracking on user input.** The only patterns run
  on source text are anchored and linear.
- **A protected release pipeline.** Releases are published from GitHub
  Actions with short-lived OIDC credentials (no long-lived pub.dev token
  exists), from version tags only, through a protected environment. Actions
  are pinned to full commit hashes and kept current by Dependabot.
