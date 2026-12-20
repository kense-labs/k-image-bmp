namespace image_bmp_core;

import std;

fn u16_le(b: const u8[:], off: i64) -> i64 {
    return (b[off] as i64) + (b[off + 1] as i64) * 256;
}

fn u32_le(b: const u8[:], off: i64) -> i64 {
    return (b[off] as i64) + (b[off + 1] as i64) * 256 + (b[off + 2] as i64) * 65536 + (b[off + 3] as i64) * 16777216;
}

fn i32_le(b: const u8[:], off: i64) -> i64 {
    let u = u32_le(b, off);
    if u >= 2147483648 {
        return u - 4294967296;
    }
    return u;
}

fn push_u16_le(out: u8[>..]&, v: i64) {
    out.push((v % 256) as u8);
    out.push(((v / 256) % 256) as u8);
}

fn push_u32_le(out: u8[>..]&, v: i64) {
    let u = if v < 0 { v + 4294967296 } else { v };
    out.push((u % 256) as u8);
    out.push(((u / 256) % 256) as u8);
    out.push(((u / 65536) % 256) as u8);
    out.push(((u / 16777216) % 256) as u8);
}

fn row_stride(width: i64, bpp: i64) -> i64 {
    return ((width * bpp + 31) / 32) * 4;
}

fn valid_bpp(bpp: i64) -> bool {
    return bpp == 1 || bpp == 4 || bpp == 8 || bpp == 24 || bpp == 32;
}

fn make_bmp(width: i64, height: i64, bpp: i64, truncate_pixels: bool) -> u8[>..] {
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
