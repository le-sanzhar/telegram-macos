// Stands in for the call library, which is long to build: the programs link, and no test here makes a call.
#include <stddef.h>
#include <stdio.h>
typedef struct { long first, second; } Nothing;
static const char *const versions[] = {"10.0.0", "11.0.0", "12.0.0", "13.0.0", "14.0.0", "7.0.0", "8.0.0", "9.0.0"};
size_t call_engine_version_count(void) { return sizeof versions / sizeof *versions; }
const char *call_engine_version(size_t index) { return index < call_engine_version_count() ? versions[index] : ""; }
Nothing call_engine_add_server(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_broadcast_add_film(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_broadcast_add_frame(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_broadcast_add_sound(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_broadcast_add_voice(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_broadcast_now(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_broadcast_play(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_broadcast_set_playing(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_call(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_capturer(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_close(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_conference(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_conference_apply(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_conference_decrypt(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_conference_encrypt(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_conference_make(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_conference_make_removal(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_conference_members(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_copy_made(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_copy_plane(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_event_bytes(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_event_voices(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_group(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_group_add_channel(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_group_add_channel_sources(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_group_identify(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_group_join(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_group_remove(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_group_request_channels(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_group_request_join(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_group_set_connected(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_group_set_noise_suppression(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_group_set_volume(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_make_key(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_next_event(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_next_frame(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_next_tapped(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_pixels(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_plane(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_prepare_to_quit(void) { return (Nothing){0, 0}; }
Nothing call_engine_public_key(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_pull_played(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_push_captured(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_receive_signaling(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_set_capturer(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_set_key(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_set_log(void) { return (Nothing){0, 0}; }
Nothing call_engine_set_muted(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_set_opus_weights(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_set_proxy(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_set_text(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_set_wake(void) { return (Nothing){0, 0}; }
Nothing call_engine_start(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_stop(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_switch_camera(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_tap_audio(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_video(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_next_decoder_message(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_decoder_message_bytes(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_decoder_answer(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
Nothing call_engine_decode_here(void) { return (Nothing){0, 0}; }
Nothing call_engine_decoder_ended(void) { fprintf(stderr, "call_engine stub: %s\n", __func__); return (Nothing){0, 0}; }
