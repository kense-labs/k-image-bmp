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
    assert(image_bmp::bmp_diagnostic(0) == "ok");
    assert(image_bmp::bmp_diagnostic(1) == "invalid_bmp_signature");
    assert(image_bmp::bmp_diagnostic(2) == "invalid_dib_header");
    assert(image_bmp::bmp_diagnostic(3) == "unsupported_bpp_or_dimensions");
    assert(image_bmp::bmp_diagnostic(4) == "truncated_pixel_array");
    assert(image_bmp::bmp_diagnostic(99) == "unknown_error");
    let cov_r_1 = image_bmp::read_bitmap("");
    assert(!cov_r_1.ok && cov_r_1.rc == 1);
    var cov_dib = image_bmp::make_bmp_fixture(4, 4, 24, false);
    cov_dib[14] = 20;
    let cov_e2 = image_bmp::read_bitmap(cov_dib[..]);
    assert(!cov_e2.ok && cov_e2.rc == 2);
    let cov_bpp = image_bmp::make_bmp_fixture(4, 4, 16, false);
    let cov_e3 = image_bmp::read_bitmap(cov_bpp[..]);
    assert(!cov_e3.ok && cov_e3.rc == 3);
    print("E2E OK");
}
