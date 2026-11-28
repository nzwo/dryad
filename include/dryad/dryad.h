#pragma once

#define _GNU_SOURCE

#ifdef DRYAD_ALSA
#include <alsa/asoundlib.h>
#endif

#include <stdbool.h>
#include <pthread.h>

#ifdef __cplusplus
#include <atomic>
#else
#include <stdatomic.h>
#endif

typedef struct dry_audio_stream dry_audio_stream;
typedef void (*dry_write_callback)(float*, dry_audio_stream*);

#ifdef DRYAD_ALSA
typedef struct {
    snd_pcm_t* pcm;
} alsa_platform_data;
#endif

struct dry_audio_stream {
    union {
        #ifdef DRYAD_ALSA
        alsa_platform_data* alsa;
        #endif
    } platformData;

    pthread_t audioThread;
    dry_write_callback writeCallback;
    void* userData;

    uint32_t sampleRate;

    uint16_t bufferSize;
    uint16_t periodSize;

    uint8_t channels;
    #ifdef __cplusplus
    std::atomic<bool> active;
    #else
    _Atomic bool active;
    #endif
};

#ifdef __cplusplus
extern "C" {
#endif

dry_audio_stream* dry_create_audio_stream(dry_write_callback writeCallback, uint8_t channels, uint32_t sampleRate, uint16_t bufferSize, uint16_t periodSize, void* userData);
void dry_close_audio_stream(dry_audio_stream* audioStream);

#ifdef __cplusplus
}
#endif
