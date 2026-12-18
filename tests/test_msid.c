/* Regression test for the retired machine SID command surface.
 * This test is offline and does not require privileges or Windows APIs. */
#include "../app/machinesid.c"

int main(void)
{
    wchar_t* status[] = { L"app", L"machinesid", L"status" };
    wchar_t* random[] = { L"app", L"machinesid", L"random" };
    wchar_t* set[] = { L"app", L"machinesid", L"set", L"1", L"2", L"3" };
    wchar_t* restore[] = { L"app", L"machinesid", L"restore" };
    wchar_t* check[] = { L"app", L"machinesid", L"check" };
    wchar_t* worker[] = { L"app", L"msid-worker", L"apply" };
    wchar_t* worker_restore[] = { L"app", L"msid-worker", L"restore" };
    wchar_t* flag[] = { L"app", L"apply", L"--machine-sid" };

    if (rs_msid_command(3, status) != 2 ||
        rs_msid_command(3, random) != 2 ||
        rs_msid_command(6, set) != 2 ||
        rs_msid_command(3, restore) != 2 ||
        rs_msid_command(3, check) != 2 ||
        rs_msid_command(3, worker) != 2 ||
        rs_msid_command(3, worker_restore) != 2 ||
        rs_msid_command(3, flag) != 2 ||
        rs_msid_command(0, NULL) != 2)
        return 1;

    puts("MSID_DISABLED_TESTS_OK");
    return 0;
}
