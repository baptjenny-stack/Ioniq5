/* Banc PC v9: reproduit build_soccurve() tel que compile dans le shim v3,
 * et imprime les octets du message sensor 26 en hex pour verification externe.
 * Les primitives buf_* sont copiees a l'identique du shim (elles sont static la-bas). */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define SENSOR_EV_TRIP_SETTINGS 26
#define EGMP_ENERGY_EMPTY_DASH  2.3f

typedef struct { unsigned char *b; size_t len, cap; } buf_t;
static void buf_need(buf_t *o, size_t n){ if (o->len+n<=o->cap) return; while (o->cap < o->len+n) o->cap*=2; o->b=(unsigned char*)realloc(o->b,o->cap); }
static void buf_init(buf_t *o){ o->cap=256; o->len=0; o->b=(unsigned char*)malloc(o->cap); }
static void buf_u8(buf_t *o, unsigned char v){ buf_need(o,1); o->b[o->len++]=v; }
static void buf_varint(buf_t *o, uint64_t v){ buf_need(o,10); do { unsigned char x=v&0x7f; v>>=7; if (v) x|=0x80; o->b[o->len++]=x; } while (v); }
static void buf_tag(buf_t *o, int field, int wire){ buf_varint(o, ((uint64_t)field<<3)|wire); }
static void buf_i32f(buf_t *o, int field, float f){
    uint32_t bits; memcpy(&bits,&f,4); buf_tag(o,field,5); buf_need(o,4);
    o->b[o->len++]=bits&0xff; o->b[o->len++]=(bits>>8)&0xff; o->b[o->len++]=(bits>>16)&0xff; o->b[o->len++]=(bits>>24)&0xff;
}
static void buf_vfield(buf_t *o, int field, uint64_t v){ buf_tag(o,field,0); buf_varint(o,v); }
static void buf_msg(buf_t *o, int field, const buf_t *sub){
    buf_tag(o,field,2); buf_varint(o,sub->len); buf_need(o,sub->len); memcpy(o->b+o->len,sub->b,sub->len); o->len+=sub->len;
}
static void buf_free(buf_t *o){ free(o->b); o->b=NULL; }

static void build_soccurve(unsigned char **out, size_t *olen, int soc, int charger, int dest)
{
    (void)soc;
    buf_t cdpz, cdqu, pt, frame;
    buf_init(&cdpz); buf_init(&cdqu);
    if (charger > 0) buf_vfield(&cdqu, 1, (uint64_t)charger);
    if (dest > 0)    buf_vfield(&cdqu, 2, (uint64_t)dest);
    static const int raws[13] = { 1, 5, 10, 20, 30, 40, 50, 60, 70, 80, 90, 95, 99 };
    for (int i = 0; i < 13; i++) {
        float shown = EGMP_ENERGY_EMPTY_DASH + (float)raws[i] * (100.0f - EGMP_ENERGY_EMPTY_DASH) / 100.0f;
        buf_init(&pt);
        buf_i32f(&pt, 3, (float)raws[i]);
        buf_i32f(&pt, 4, shown);
        buf_msg(&cdqu, 4, &pt);
        buf_free(&pt);
    }
    buf_msg(&cdpz, 1, &cdqu);
    buf_free(&cdqu);
    buf_t wrap; buf_init(&wrap);
    buf_msg(&wrap, 1, &cdpz);
    buf_free(&cdpz);
    buf_init(&frame);
    buf_u8(&frame, 0x80); buf_u8(&frame, 0x03);
    buf_msg(&frame, SENSOR_EV_TRIP_SETTINGS, &wrap);
    buf_free(&cdpz);
    *out = frame.b; *olen = frame.len;
}

int main(int argc, char **argv)
{
    int charger = argc > 1 ? atoi(argv[1]) : 0;
    int dest    = argc > 2 ? atoi(argv[2]) : 0;
    unsigned char *p; size_t n;
    build_soccurve(&p, &n, 66, charger, dest);
    for (size_t i = 0; i < n; i++) printf("%02x", p[i]);
    printf("\n");
    free(p);
    return 0;
}
