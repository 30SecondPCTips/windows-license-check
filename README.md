# Windows License Check

Find out in a few seconds whether your Windows license is **Retail**, **OEM** or **Volume**, and whether Windows is activated, explained in plain English.

It reads the same information as `slmgr /dli`, then tells you what it means for you.

## What it shows

- Your Windows edition (for example, Windows 11 Pro)
- Whether Windows is activated
- Your license type: **Retail**, **OEM** or **Volume**, and what that means
- The last 5 characters of the installed key (the same as Windows shows)
- Whether your PC has a key stored in its firmware by the PC maker (only the description, never the key)

## Safe by design

- **Read-only.** It changes nothing on your PC.
- **No administrator rights needed.**
- **Offline.** It sends nothing anywhere.
- **One short file.** You can read every line before you run it.

## How to run it

1. Download [`Check-WindowsLicense.ps1`](https://github.com/30SecondPCTips/windows-license-check/releases/latest/download/Check-WindowsLicense.ps1). One click: the file goes to your Downloads folder.
2. Open the Start menu, type **PowerShell** and open **Windows PowerShell**.
3. Paste this line and press Enter:

   ```powershell
   powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\Check-WindowsLicense.ps1"
   ```

   `-ExecutionPolicy Bypass` only applies to this one run. It does not change your PC's settings.

## Example output

```text
Windows license check
---------------------
Windows edition : Windows 11 Pro
Activated       : Yes
License type    : RETAIL
What it means   : You can move this license to another PC (one PC at a time).
Key ends with   : XXXXX
Windows says    : Windows(R) Operating System, RETAIL channel
Firmware key    : None found
```

## What the license types mean

| License type | Made for | Move it to a new PC? |
| --- | --- | --- |
| Retail | Anyone buying Windows on its own | Yes, to one PC at a time |
| OEM | PC makers and system builders, for a new PC they sell | No, it stays with the first PC it activates on |
| Volume | Businesses, schools and organizations | No, and it is not meant for home buyers |

**One catch:** run the check right after you activate with the key you bought. If Windows was upgraded or activated another way in between, the result may describe a different license.

## Use it in your own scripts

```powershell
$info = & .\Check-WindowsLicense.ps1 -AsObject
$info.LicenseType   # Retail, OEM, Volume or Unknown
```

## Learn more

- Windows not activated? [windows-not-activated](https://github.com/30SecondPCTips/windows-not-activated) finds out why (motherboard change, update, reinstall) and what fixes it
- Watch: [OEM or Retail Windows key? Know this before you pay](https://www.youtube.com/shorts/OnktGw5Gk5Q) (30-second video)
- Full guide: [OEM vs Retail Windows Keys: what's the difference and how to check yours](https://kbkeys.com/oem-vs-retail-windows-keys/)
- More short tips: [30 Second PC Tips on YouTube](https://www.youtube.com/@30SecondPCTips)

30 Second PC Tips is made by [KBKeys](https://kbkeys.com), an online store that sells Windows and Office keys.

## License

[MIT](LICENSE). Use it, change it and share it freely.

Microsoft and Windows are trademarks of Microsoft. This project is not affiliated with or endorsed by Microsoft.
