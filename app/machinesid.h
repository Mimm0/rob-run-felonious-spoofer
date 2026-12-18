#ifndef RS_MACHINESID_H_INCLUDED
#define RS_MACHINESID_H_INCLUDED

#include <wchar.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Reject all retired machine SID commands without touching Windows account data. */
int rs_msid_command(int argc, wchar_t** argv);

#ifdef __cplusplus
}
#endif

#endif
