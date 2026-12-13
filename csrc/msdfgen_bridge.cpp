#include <ft2build.h>
#include FT_FREETYPE_H

#include "msdfgen/msdfgen_bridge.h"
#include "msdfgen.h"
#include "msdfgen-ext.h"

extern "C" {

void* msdf_adoptFreetypeFont(void* ft_face) {
    return (void*)msdfgen::adoptFreetypeFont((FT_Face)ft_face);
}

void msdf_destroyFont(void* font) {
    msdfgen::destroyFont((msdfgen::FontHandle*)font);
}

void* msdf_createShape(void) {
    return (void*)(new msdfgen::Shape());
}

void msdf_destroyShape(void* shape) {
    delete (msdfgen::Shape*)shape;
}

void msdf_normalizeShape(void* shape) {
    ((msdfgen::Shape*)shape)->normalize();
}

void msdf_edgeColoringSimple(void* shape, double angle_threshold) {
    msdfgen::edgeColoringSimple(*(msdfgen::Shape*)shape, angle_threshold);
}

void* msdf_createBitmap(int width, int height, msdf_YAxisOrientation y_orientation) {
    return (void*)(new msdfgen::Bitmap<float, 3>(width, height, (msdfgen::YAxisOrientation)y_orientation));
}

void msdf_destroyBitmap(void* bitmap) {
    delete (msdfgen::Bitmap<float, 3>*)bitmap;
}

float* msdf_getBitmapRow(void* bitmap, int y) {
    return (*(msdfgen::Bitmap<float, 3>*)bitmap)(0, y);
}

bool msdf_loadGlyph(void* shape, void* font, unsigned int glyph_index, double* out_advance) {
    return msdfgen::loadGlyph(
        *(msdfgen::Shape*)shape,
        (msdfgen::FontHandle*)font,
        msdfgen::GlyphIndex(glyph_index),
        msdfgen::FONT_SCALING_NONE,
        out_advance
    );
}

void msdf_generateMSDF(void* bitmap, void* shape, double scale, double offset_x, double offset_y, double range) {
    using namespace msdfgen;
    Projection proj(Vector2(scale, scale), Vector2(offset_x, offset_y));
    MSDFGeneratorConfig config;
    generateMSDF(*(Bitmap<float, 3>*)bitmap, *(const Shape*)shape, proj, Range(range / scale), config);
}

}
