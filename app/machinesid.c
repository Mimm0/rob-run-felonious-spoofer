/* Machine SID modification is intentionally disabled.
 * The former implementation wrote directly to Windows account security data.
 * Keep this command entry point only to reject legacy invocations, including
 * invocations of the retired privileged worker. Never launch a child process,
 * read or write the SAM, or touch existing backup/journal files here. */
#include "machinesid.h"
#include <stdio.h>

int rs_msid_command(int argc, wchar_t** argv)
{
    (void)argc;
    (void)argv;
    fwprintf(stderr,
        L"MachineSid: disabled for Windows account safety. No machine SID change was made.\n"
        L"If a previous version changed the SID, preserve its backup files and seek Windows recovery.\n");
    return 2;
}
