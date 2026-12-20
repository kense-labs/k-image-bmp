import std;
import image_bmp from "..";

fn main() {
    let raw = image_bmp::make_bmp_fixture(5, 4, 24, false);
    let r = image_bmp::read_bitmap(raw[..]);
    assert(r.ok && r.rc == 0 && r.width == 5 && r.height == 4 && r.row_stride == 16 && r.pixel_bytes == 64 && !r.top_down);

    let trunc = image_bmp::make_bmp_fixture(5, 4, 24, true);
    let e = image_bmp::read_bitmap(trunc[..]);
    assert(!e.ok && e.rc == 4);
    assert(image_bmp::bmp_diagnostic(e.rc) == "truncated_pixel_array");

    let td = image_bmp::make_bmp_fixture(3, -2, 32, false);
    let r2 = image_bmp::read_bitmap(td[..]);
    assert(r2.ok && r2.top_down && r2.height == 2 && r2.row_stride == 12);
    print("E2E OK");
}
