# Portable updates for Windows x64

**Automatic updates start off.** Open **Manage Updates.cmd** in the folder containing the game launchers. Choose **1** to opt in for this folder, **2** to turn it off, **3** to check without downloading a package, **4** for a one-time update, or **5** to roll back. Close the game before changing versions.

Use the Wargus download to update both the game and its matching Stratagus engine. Use the standalone Stratagus updater only for a separate engine installation. The standalone **Play Stratagus.cmd** accepts a compatible game data folder as its first argument. You can also drag a data folder onto that launcher. Running an engine executable directly skips the update check.

## What happens at startup

An opted-in launcher checks the public GitHub releases for this fork. It accepts numbered Coda previews, including prereleases. An update downloads a Windows ZIP and its detached signature, checks GitHub's asset sizes and SHA-256 values, verifies the signature against the public key built into the helper, and checks the package version and manifest. The helper then installs the matching files and retains one rollback copy under `.coda-updates`. The installation needs a local writable directory and .NET Framework 4.8 or later.

- The helper never asks for administrator access or a GitHub login. No background service, scheduled task, or usage reporting is installed. GitHub receives the usual download requests. Local files stay on your machine.
- The update excludes profiles, saves, locally built packs, extracted game resources and `data/scripts/wc2-config.lua`. A changed managed file stops the update so you can keep your edits. Unlisted files are left alone.
- If GitHub is unavailable or verification fails, the launcher can use the existing build. A concurrent update or unfinished recovery blocks play until the folder is consistent. Leave the hidden state folder alone. If power was lost, start the launcher again so it can restore the previous files. Recovery and rollback disable automatic updates.
- Use a new folder for a changed package layout, new updater protocol or signing key. This version keeps the installed launcher scripts and update helper in place. The archive manifest describes the original ZIP, including the starter preferences. The helper checks just the managed files in an existing installation.
- For multiplayer, keep everyone on the same game and engine version. Disable automatic updates for a group that needs to stay on one build. The updater does not convert saves.

## Command line

Run `CodaUpdate.exe` without options for the menu. The options are `--enable`, `--disable`, `--check`, `--update`, `--rollback` and `--startup`. The last option checks for new previews only if this folder has opted in. Exit code 0 means success, 1 means no change after an error, and 2 means do not launch until the issue is resolved.

To verify a new download with a previously trusted helper, place its matching `.zip.sig` next to the ZIP and run `CodaUpdate.exe --verify "path-to-download.zip"`. The ZIP signature is separate from Windows Authenticode. The executables do not carry Authenticode signatures. The first install relies on obtaining the correct helper and public key. Compare the SHA-256 values with the release and use a trusted copy of the source if building your own verifier.

## Building and testing

The shared source is in the Wargus fork under `tools/coda-update`. Run `build.cmd C:\Build\CodaUpdate` from that directory using a fresh output directory outside either checkout. The build uses the 64-bit .NET Framework compiler. The offline suite uses temporary game and engine folders and a disposable test key. Tests cover opt-in, disabled and offline startup, release selection, digest and signature checks, package structure, user edits, locked files, interrupted writes, recovery and rollback.

For a release, package only `CodaUpdate.exe` from that build. The `prepare` function in `portable.py` adds the launcher checks, menu, version marker and SHA-256 manifest to the portable file set. It expects the original launchers, payload and documentation. Sign the finished ZIP using the matching protected release key and publish the ZIP plus its adjacent `.sig` file. Do not distribute the signing key, signer or tests in a player package.

The signing utility uses a fresh RSA-3072 key and Windows current-user data protection. To create an independent channel, replace the fixed repository and release names, generate a new protected key outside the checkout and embed its public XML before distributing the first helper. The `new` command refuses existing files. Only the Windows account that protected the key can normally sign with that file. Plan for a manual upgrade if the key becomes unavailable. Never commit the protected key.

~~~text
ReleaseSigner new PRIVATE.dpapi PUBLIC.xml
ReleaseSigner sign PRIVATE.dpapi PUBLIC.xml PACKAGE.zip PACKAGE.zip.sig
~~~

[GitHub release metadata](https://docs.github.com/en/rest/releases/releases#list-releases) · [GitHub release assets](https://docs.github.com/en/rest/releases/assets#get-a-release-asset) · [Windows data protection](https://learn.microsoft.com/en-us/dotnet/api/system.security.cryptography.protecteddata.protect?view=netframework-4.8.1)
