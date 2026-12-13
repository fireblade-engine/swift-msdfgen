#pragma once

#ifdef __cplusplus
extern "C" {
#endif

#include <stdbool.h>

typedef enum {
    MSDF_Y_UPWARD = 0,
    MSDF_Y_DOWNWARD = 1
} msdf_YAxisOrientation;

void* msdf_adoptFreetypeFont(void* ft_face);
void msdf_destroyFont(void* font);

void* msdf_createShape(void);
void msdf_destroyShape(void* shape);
void msdf_normalizeShape(void* shape);
void msdf_edgeColoringSimple(void* shape, double angle_threshold);

void* msdf_createBitmap(int width, int height, msdf_YAxisOrientation y_orientation);
void msdf_destroyBitmap(void* bitmap);
float* msdf_getBitmapRow(void* bitmap, int y);

bool msdf_loadGlyph(void* shape, void* font, unsigned int glyph_index, double* out_advance);
void msdf_generateMSDF(void* bitmap, void* shape, double scale, double offset_x, double offset_y, double range);

#ifdef __cplusplus
}
#endif
