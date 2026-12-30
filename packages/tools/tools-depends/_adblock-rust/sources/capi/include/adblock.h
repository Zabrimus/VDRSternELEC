/* SPDX-License-Identifier: MPL-2.0 */
/*
 * C interface of adblock-rust (https://github.com/brave/adblock-rust).
 *
 * All strings are UTF-8 and terminated by 0. Returned strings belong to the caller and must
 * be released with adblock_string_free(). All *_free functions accept NULL.
 *
 * An engine can be used by several threads at the same time. Exceptions are
 * adblock_engine_use_resources() and adblock_engine_free(): no other call may be active.
 */
#ifndef ADBLOCK_H
#define ADBLOCK_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct adblock_engine adblock_engine;

typedef struct adblock_result {
  bool block;          /* the request shall be blocked */
  bool important;      /* a rule with the option "important" matched */
  bool exception;      /* an exception rule (@@) matched */
  char *redirect;      /* data: URL to deliver instead of the request or NULL */
  char *rewritten_url; /* URL without the parameters removed by $removeparam or NULL */
} adblock_result;

/* Creates an engine from filter lists. Several lists can be joined with a newline.
 * Rules which can't be parsed are ignored. Returns NULL if rules is not valid UTF-8. */
adblock_engine *adblock_engine_new(const char *rules, size_t rules_len);

/* Creates an engine from the data of adblock_engine_serialize(). This is a lot faster than
 * parsing the lists. Returns NULL if the data is damaged or of an incompatible version. */
adblock_engine *adblock_engine_deserialize(const uint8_t *data, size_t data_len);

/* Returns the engine in a binary format, release it with adblock_buffer_free().
 * The resources are not included. */
uint8_t *adblock_engine_serialize(const adblock_engine *engine, size_t *data_len);

void adblock_engine_free(adblock_engine *engine);

/* Sets the resources for $redirect and ##+js(...) as JSON array:
 * [{"name": "", "aliases": [], "kind": {"mime": "text/plain"}, "content": "<base64>"}] */
bool adblock_engine_use_resources(adblock_engine *engine, const char *json);

/* Checks a request.
 * source_url:   URL of the page which causes the request
 * request_type: document, subdocument, stylesheet, script, image, font, media, object,
 *               xmlhttprequest, websocket, ping, csp_report, popup or other
 * method:       HTTP method, NULL is GET
 * result:       details or NULL, release it with adblock_result_free()
 * Returns true if the request shall be blocked, false also in case of an error. */
bool adblock_engine_check(const adblock_engine *engine, const char *url, const char *source_url,
                          const char *request_type, const char *method, adblock_result *result);

/* Returns the cosmetic filters of a page as JSON object or NULL:
 * hide_selectors, procedural_actions, exceptions, injected_script, generichide */
char *adblock_engine_cosmetic_resources(const adblock_engine *engine, const char *url);

/* Returns the selectors to hide for the CSS classes and ids found in a page as JSON array or
 * NULL. The parameters are JSON arrays of strings, exceptions is the value from
 * adblock_engine_cosmetic_resources(). Not to be used if generichide is true. */
char *adblock_engine_hidden_selectors(const adblock_engine *engine, const char *classes,
                                      const char *ids, const char *exceptions);

void adblock_result_free(adblock_result *result);
void adblock_string_free(char *string);
void adblock_buffer_free(uint8_t *data, size_t data_len);

#ifdef __cplusplus
}
#endif

#endif
