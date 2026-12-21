namespace image_bmp_core;

import std;

inline fn u16_le(b: const u8[:], off: i64) -> i64 {
    let i0 = off; let i1 = off + 1; let b0: i64 = if i0 >= 0 && i0 < b.len { b[i0] } else { 0 }; let b1: i64 = if i1 >= 0 && i1 < b.len { b[i1] } else { 0 }; return b0 | (b1 << 8);
}

inline fn u32_le(b: const u8[:], off: i64) -> i64 {
    let i0 = off; let i1 = off + 1; let i2 = off + 2; let i3 = off + 3; let b0: i64 = if i0 >= 0 && i0 < b.len { b[i0] } else { 0 }; let b1: i64 = if i1 >= 0 && i1 < b.len { b[i1] } else { 0 }; let b2: i64 = if i2 >= 0 && i2 < b.len { b[i2] } else { 0 }; let b3: i64 = if i3 >= 0 && i3 < b.len { b[i3] } else { 0 }; return b0 | (b1 << 8) | (b2 << 16) | (b3 << 24);
}

inline fn i32_le(b: const u8[:], off: i64) -> i64 {
    let u = u32_le(b, off);
    if u >= 2147483648 {
        return u - 4294967296;
    }
    return u;
}

inline fn push_u16_le(out: u8[>..]&, v: i64) {
    out.push((v & 255) as u8);
    out.push(((v >> 8) & 255) as u8);
}

inline fn push_u32_le(out: u8[>..]&, v: i64) {
    let u = if v < 0 { v + 4294967296 } else { v };
    out.push((u & 255) as u8);
    out.push(((u >> 8) & 255) as u8);
    out.push(((u >> 16) & 255) as u8);
    out.push(((u >> 24) & 255) as u8);
}

inline fn row_stride(width: i64, bpp: i64) -> i64 {
    return ((width * bpp + 31) >> 5) << 2;
}

inline fn valid_bpp(bpp: i64) -> bool {
    return bpp == 1 || bpp == 4 || bpp == 8 || bpp == 24 || bpp == 32;
}

inline fn make_bmp(width: i64, height: i64, bpp: i64, truncate_pixels: bool) -> u8[>..] {
    let ah = if height < 0 { -height } else { height };
    let stride = row_stride(if width > 0 { width } else { 1 }, if bpp > 0 { bpp } else { 24 });
    let pix_bytes = stride * (if ah > 0 { ah } else { 1 });
    let total = 54 + pix_bytes;
    var out: u8[>..] = [];
    out.push(66);
    out.push(77);
    push_u32_le(out, total);
    push_u32_le(out, 0);
    push_u32_le(out, 54);
    push_u32_le(out, 40);
    push_u32_le(out, width);
    push_u32_le(out, height);
    push_u16_le(out, 1);
    push_u16_le(out, bpp);
    push_u32_le(out, 0);
    push_u32_le(out, pix_bytes);
    push_u32_le(out, 2835);
    push_u32_le(out, 2835);
    push_u32_le(out, 0);
    push_u32_le(out, 0);
    let actual_pix = if truncate_pixels && pix_bytes > 4 { pix_bytes - 4 } else { pix_bytes };
    for _ in 0..actual_pix {
        out.push(0);
    }
    return out;
}
