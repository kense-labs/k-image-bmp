namespace image_bmp;

import std;
import .internal.image_bmp_core;

struct BitmapInfo {
    ok:          bool = false,
    rc:          i64  = 0,
    width:       i64  = 0,
    height:      i64  = 0,
    top_down:    bool = false,
    bpp:         i64  = 0,
    row_stride:  i64  = 0,
    pixel_bytes: i64  = 0,
}

inline fn bmp_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_bmp_signature"; }
    if rc == 2 { return "invalid_dib_header"; }
    if rc == 3 { return "unsupported_bpp_or_dimensions"; }
    if rc == 4 { return "truncated_pixel_array"; }
    return "unknown_error";
}

inline fn make_bmp_fixture(width: i64, height: i64, bpp: i64, truncate_pixels: bool) -> u8[>..] {
    return image_bmp_core::make_bmp(width, height, bpp, truncate_pixels);
}

inline fn read_bitmap(data: const u8[:]) -> BitmapInfo {
    if data.len < 54 || data[0] != 66 || data[1] != 77 {
        return BitmapInfo { ok: false, rc: 1, .. };
    }
    let pixel_offset = image_bmp_core::u32_le(data, 10);
    let dib_size = image_bmp_core::u32_le(data, 14);
    let planes = image_bmp_core::u16_le(data, 26);
    if dib_size < 40 || planes != 1 {
        return BitmapInfo { ok: false, rc: 2, .. };
    }
    let width = image_bmp_core::i32_le(data, 18);
    let raw_h = image_bmp_core::i32_le(data, 22);
    let bpp = image_bmp_core::u16_le(data, 28);
    let top_down = raw_h < 0;
    let height = if top_down { -raw_h } else { raw_h };
    if width <= 0 || height <= 0 || width > 16384 || height > 16384 || !image_bmp_core::valid_bpp(bpp) {
        return BitmapInfo { ok: false, rc: 3, .. };
    }
    let stride = image_bmp_core::row_stride(width, bpp);
    let needed = stride * height;
    if pixel_offset < 54 || pixel_offset + needed > data.len {
        return BitmapInfo { ok: false, rc: 4, .. };
    }
    return BitmapInfo {
        ok:          true,
        rc:          0,
        width:       width,
        height:      height,
        top_down:    top_down,
        bpp:         bpp,
        row_stride:  stride,
        pixel_bytes: needed,
    };
}
