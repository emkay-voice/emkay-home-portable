Emkay Home – the house's OpenVoiceOS, on this computer
======================================================

Emkay Home ties the Emkays in your home together and can run your lights and
heat. It runs on Linux, so on Windows and macOS this kit makes a small Linux
for it first. Everything stays in the house.

A computer that sleeps is a house that sleeps. To try Emkay Home, this is
fine; for a house that is always on, a Raspberry Pi or an old PC is better
(github.com/emkay-voice/emkay-home-bootable).

Windows   Double-click "Start Emkay Home.bat". Windows 11, or Windows 10 with
          WSL from the Microsoft Store.
          Windows may say it protected your PC (the kit isn't signed – that
          costs money every year): click "More info", then "Run anyway".
          If Windows keeps asking, the files still carry the download's
          "Mark of the Web": right-click the zip, Properties, tick "Unblock",
          OK, and unzip it again.
          The first time it may turn on WSL (then restart the PC and start it
          again), and asks once as administrator to let phones on your network
          reach the house. It sets WSL's networking to "mirrored" in
          %USERPROFILE%\.wslconfig – for all your WSL distributions.

macOS     Double-click "Start Emkay Home.command". macOS 13 or newer.
          The first time, macOS blocks it, because it isn't signed by Apple.
          Let it through once: right-click it, choose Open, and confirm (on
          macOS 15: try to open it, then System Settings > Privacy &
          Security > "Open Anyway"). The launcher then lets the rest of the
          kit through itself. Or, in Terminal:
            xattr -dr com.apple.quarantine /path/to/Emkay-Home
          It fetches Lima (github.com/lima-vm) for the small Linux, once.

Linux     In a terminal:   sh /path/to/Emkay-Home/start-linux.sh
          (the same as the one line on emkay.ai)

The first start takes a while – it fetches OpenVoiceOS and Emkay Home. Then
the house's page opens in your browser: pair your Emkays from there.
"Stop Emkay Home" stops it; "Start" starts it again, much faster.
