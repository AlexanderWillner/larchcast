# Security Policy

## Supported versions

Current stable and beta releases are supported. Update (`brew upgrade --cask larchcast`) before
reporting a problem. The `Larchcast Dev.app` development channel is for local development and is not
a supported release.

## Reporting a vulnerability

Report privately through GitHub: open the repository's **Security** tab and choose
**Report a vulnerability**, or use
<https://github.com/AlexanderWillner/larchcast/security/advisories/new>. If private reporting is
unavailable, email <info@netcee.de> with "Security" in the subject. Please do not disclose a
vulnerability publicly until a fix is available.

Include:

- your macOS version and Larchcast version and channel;
- clear reproduction steps and the impact you expect;
- any relevant logs or a recording, with secrets and personal data removed;
- if an AI tool helped find the problem, say so, and confirm the finding yourself before reporting.

We will acknowledge the report, investigate, and keep you posted as we work on a fix and a release.

## Scope

Larchcast is an offline-first menu-bar launcher. Of particular interest:

- **Accessibility (TCC)**: anything that widens what the paste or input grants enable.
- **Clipboard history**: text and images cached on disk; unintended exposure or capture.
- **Network**: Larchcast is offline by default, and every networked feature is consent-gated. A path
  that reaches the network without consent, or survives consent being withdrawn, is high severity.
- **AI providers and MCP**: API keys, custom headers, OAuth tokens and server secrets stay in the
  login Keychain. A path that leaks them into logs, backups, settings files or requests to another
  endpoint is in scope.
- **Raycast extensions**: the JavaScriptCore host runs untrusted third-party code. A path that lets
  an extension escape its sandbox, read another extension's data, or bypass the extension consent
  switch is in scope.
- **Hotkeys**: the in-house hotkey stack and the Input Monitoring grant.
- **Signing and distribution**: the DMG, ZIP, update signature and Homebrew cask chain.

Out of scope: anything that needs existing code execution, administrator rights, or physical access
to an unlocked Mac; reports about third-party extensions that should go to their authors; and
upstream Tinycast-only issues that this fork has already changed (see
[`docs/COMPATIBILITY.md`](docs/COMPATIBILITY.md)).

See [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md) for community rules.
