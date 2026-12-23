/* Given the measured C calls, when four C99 threads use both forms, then they agree with serial calls. */
#include "ricemath_aero_basic_uncertain.h"
#include <pthread.h>
#include <stdio.h>
#include <string.h>

typedef struct {
    rm_aero_basic_naca4_camber_result r64;
    rm_aero_basic_naca4_camber_result_f32 r32;
    rm_measured_out one;
    int32_t code;
} Run;

static Run once(void)
{
    Run r;
    rm_measured m = {0.02, 0.002};
    rm_measured p = {0.4, 0.002};
    rm_measured x = {0.3, 0.002};
    rm_measured_f32 m32 = {0.02f, 0.002f};
    rm_measured_f32 p32 = {0.4f, 0.002f};
    rm_measured_f32 x32 = {0.3f, 0.002f};
    rm_measured lam = {0.099, 0.004};
    memset(&r, 0, sizeof r);
    r.code = rm_aero_basic_naca4_camber_u(m, p, x, &r.r64, NULL);
    r.code += rm_aero_basic_naca4_camber_f32_u(m32, p32, x32, &r.r32, NULL);
    r.code += rm_aero_basic_thwaites_h_cb_u(lam, &r.one, NULL);
    return r;
}

static void *work(void *arg)
{
    Run *res = (Run *)arg;
    Run first = once();
    int i;
    for (i = 0; i < 500; ++i) {
        Run now = once();
        if (memcmp(&now, &first, sizeof now) != 0) {
            first.code = -1;
        }
    }
    *res = first;
    return NULL;
}

int main(void)
{
    pthread_t t[4];
    Run res[4];
    Run serial = once();
    int i;
    int failed = 0;
    for (i = 0; i < 4; ++i) {
        memset(&res[i], 0, sizeof res[i]);
        if (pthread_create(&t[i], NULL, work, &res[i]) != 0) {
            return 2;
        }
    }
    for (i = 0; i < 4; ++i) {
        (void)pthread_join(t[i], NULL);
        if (res[i].code != 0 || memcmp(&res[i], &serial, sizeof serial) != 0) {
            failed = 1;
        }
    }
    if (serial.one.note != (1u | (1u << 8))) {
        failed = 1;
    }
    if (strcmp(rm_aero_basic_note_text(serial.one.note),
               "input 1 is within 2 standard deviations of a limit or a seam") != 0) {
        failed = 1;
    }
    {
        rm_measured bad = {0.4, -1.0};
        rm_measured ok = {0.02, 0.0};
        rm_aero_basic_naca4_camber_result r;
        memset(&r, 0x5a, sizeof r);
        if (rm_aero_basic_naca4_camber_u(ok, bad, ok, &r, NULL) != 8 + 256 * 2) {
            failed = 1;
        }
        if (r.yc.note != 0x5a5a5a5au) {
            failed = 1;
        }
    }
    (void)printf(failed ? "FAIL\n" : "ok\n");
    return failed;
}
