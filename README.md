<p align="center"><img src="https://raw.githubusercontent.com/emkay-voice/emkay-home-bootable/main/image/files/usr/local/share/emkay-home-setup/icon.svg" alt="Emkay Home" width="120"></p>

<h1 align="center">emkay-home-portable</h1>

<p align="center"><b>Emkay Home on the computer you already have – Windows, macOS or Linux.</b><br>
Unzip, double-click <i>Start Emkay Home</i>, and the house's page opens.</p>

<p align="center">
  <a href="https://github.com/emkay-voice/emkay-home-portable/releases"><img src="https://img.shields.io/github/v/release/emkay-voice/emkay-home-portable?include_prereleases&label=release" alt="Release"></a>
  <a href="https://github.com/emkay-voice/emkay-home-portable/actions/workflows/build.yml"><img src="https://github.com/emkay-voice/emkay-home-portable/actions/workflows/build.yml/badge.svg" alt="build"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Apache--2.0-blue" alt="Apache-2.0"></a>
</p>

> **Early alpha.** The Windows and macOS launchers have not yet been tried on
> many real machines – reports are very welcome in
> [emkay-home](https://github.com/emkay-voice/emkay-home/issues).

[Emkay Home](https://github.com/emkay-voice/emkay-home) is the house's
OpenVoiceOS. It runs on Linux, so on Windows and macOS it needs a small
Linux underneath. This kit makes that Linux and hides it: one launcher to
start the house, one to stop it, in Emkay's twelve languages.

**A computer that sleeps is a house that sleeps.** This is a good way to try
Emkay Home, or to run it on a PC that is on anyway. For a house that is
always on, a Raspberry Pi or an old PC is better:
[emkay-home-bootable](https://github.com/emkay-voice/emkay-home-bootable).

## Get it

Download `emkay-home-portable-<version>.zip` from the
[releases](https://github.com/emkay-voice/emkay-home-portable/releases) and
unzip it anywhere – a folder, or a USB stick.

| | Start | How the Linux is made |
|---|---|---|
| **Windows** 11, or 10 with WSL from the Store | `Start Emkay Home.bat` | **WSL 2**: a Debian of its own, `EmkayHome`, with systemd. WSL's networking is set to *mirrored*, so the house has the PC's own address, and one firewall rule lets phones reach ports 80, 443 and 8500. |
| **macOS** 13 or newer | `Start Emkay Home.command` | **[Lima](https://github.com/lima-vm/lima)** with Apple's own virtualization: a Debian 13 VM whose ports 80, 443 and 8500 are forwarded to the Mac's address. Lima is fetched once, checked against its release checksums. |
| **Linux** | `sh start-linux.sh` | none – Emkay Home's installer directly, as the one line on emkay.ai |

Then Emkay Home's own installer runs inside (the first time only – it
fetches OpenVoiceOS and Emkay Home, which takes a while), and the house's
page opens in your browser. *Stop Emkay Home* stops it; starting again is
quick.

## Files from the internet

Windows and macOS mark what you download, and are wary of programs that
aren't signed (signing costs a yearly fee, and notarising every release):

- **Windows** may say it *protected your PC*: click **More info**, then
  **Run anyway**. The launcher then unblocks the rest of the kit
  (`Unblock-File`), so Windows doesn't ask for every file. If it keeps
  asking: right-click the zip, **Properties**, tick **Unblock**, and unzip
  again.
- **macOS** blocks the `.command` the first time: right-click it, **Open**,
  and confirm (macOS 15: try to open it, then **System Settings → Privacy &
  Security → Open Anyway**). The launcher then clears the quarantine on the
  rest of the kit (`xattr -dr com.apple.quarantine`). Lima is fetched with
  `curl`, which macOS doesn't quarantine.

The same is in `README.txt` inside the zip.

## Inside

- [`kit/`](kit) – what's in the zip: the launchers, `README.txt`, and
  `texts.txt` – everything they say, in Emkay's twelve languages, shared by
  the Windows and the macOS/Linux launcher.
- [`kit/windows/emkay-home.ps1`](kit/windows/emkay-home.ps1) and
  [`kit/unix/emkay-home.sh`](kit/unix/emkay-home.sh) – the launchers, with
  what they do step by step at the top.
- [`tools/check.py`](tools/check.py) – every text in every language.

Built and published only by [GitHub Actions](.github/workflows/build.yml).

## Not yet

- A real app with a window (start, stop, the QR code, start with the
  computer) instead of a console.
- `emkay-home.local` on Windows and macOS: use the address the launcher shows.

## License

Apache-2.0. WSL, Lima and Debian come under their own licenses.
