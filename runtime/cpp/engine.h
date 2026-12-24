#ifndef DINOV2_ENGINE_H
#define DINOV2_ENGINE_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct dinov2_engine dinov2_engine;

dinov2_engine *dinov2_open(const char *metadata);
int dinov2_infer(dinov2_engine *engine, const uint16_t *input,
                 uint16_t *cls, uint16_t *patch, double *run_wait_ms);
const char *dinov2_error(void);
void dinov2_close(dinov2_engine *engine);

#ifdef __cplusplus
}
#endif
#endif
