# Machine SID recovery (case-specific)

This directory preserves a maintainer-provided manual recovery script for a reported Windows administrator-access failure. It is not integrated into the application's build, apply, or restore workflows and is not a preventative fix.

The original script is specific to the affected machine: it checks for a `C:\Users\Root` profile, assumes a matching local `msid.bak` backup, and requires an already-authorized SYSTEM context. It directly writes protected Windows account data and may replace a Windows system file. It has not been validated on other machines or Windows versions; a successful registry read-back is not proof of restored administrator privileges. An interrupted or incorrect write can leave Windows unusable.

Do not treat this as a general-purpose recovery procedure. Preserve existing backups and use supported Windows recovery options or qualified IT assistance for affected systems.

The existing application code and machine SID functionality are unchanged by this addition.
