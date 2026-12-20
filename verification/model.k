import std;
import image_bmp from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let ws:   i64[2] = [0, 5];
    let hs:   i64[2] = [-4, 4];
    let bpps: i64[4] = [8, 16, 24, 32];
    for wi in 0..2 {
        for hi in 0..2 {
            for bi in 0..4 {
                for tr in 0..2 {
                    let w = ws[wi];
                    let h = hs[hi];
                    let bpp = bpps[bi];
                    let buf = image_bmp::make_bmp_fixture(w, h, bpp, tr == 1);
                    let res = image_bmp::read_bitmap(buf[..]);
                    let valid_b = bpp == 1 || bpp == 4 || bpp == 8 || bpp == 24 || bpp == 32;
                    let exp = (w > 0) && valid_b && (tr == 0);
                    let exp_stride = ((w * bpp + 31) / 32) * 4;
                    let ah = if h < 0 { -h } else { h };
                    let post = if exp {
                        res.rc == 0 && res.row_stride == exp_stride && res.pixel_bytes == exp_stride * ah && res.top_down == (h < 0)
                    } else {
                        res.rc > 0 && res.pixel_bytes == 0
                    };
                    law(idx, exp, res.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
