# 07 - Windows identity

Not everything is hardware. Windows also carries identifiers that describe the
installation rather than the machine, and several of them survive a hardware
change.

## What the product changes

| Value | Location | Notes |
| --- | --- | --- |
| `MachineGuid` | `HKLM\SOFTWARE\Microsoft\Cryptography` | classic install identifier |
| `ProductId` | `HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion` | re-formatted, keeps its grouping |
| `InstallDate`/`InstallTime` | same key | kept consistent with each other |
| `SQMClient\MachineId` | `HKLM\SOFTWARE\Microsoft\SQMClient` | telemetry identifier |
| `DigitalProductId` | `...\CurrentVersion` | re-seeded |
| Machine SID | Windows account security data | Not modified |

## Machine SID safety

The former machine SID feature is disabled. Changing the local security
identifier in the account database without keeping dependent security state
consistent can disrupt account resolution and administrator access. Successful
binary read-back does not demonstrate that sign-in or elevation still works.

The GUI option is disabled. Legacy `--machine-sid` and machine SID commands
return an error; they no longer launch a privileged worker or modify the account
database.

If an earlier build affected your administrator access, stop using that build.
Preserve any existing `msid.bak` and `msid.dat` files securely and do not copy
them to another machine. The updated build prevents new SID writes but does not
repair earlier changes. Use Microsoft-supported
[Windows recovery options](https://support.microsoft.com/en-us/windows/experience/backup-recovery/recovery-options-in-windows),
such as an appropriate known-good restore point or recovery image, and consult
the device administrator or Microsoft Support if necessary. Do not replace
Windows sign-in or accessibility executables to bypass account access.

## Consistency matters

`InstallDate` and `InstallTime` are two representations of the same moment. If
you change one and not the other, the install looks edited. The product derives
both from a single timestamp.

## What stays physical

- The Windows build and edition (`CurrentBuild`, `DisplayVersion`) - changing
  those changes how Windows describes itself, not who you are.
- Activation state.

Next: [verification and restore](08-verification-and-restore.md).
