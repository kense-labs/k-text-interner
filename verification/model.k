import std;
import text_interner from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for max_s in 1..4 {
        for max_b in 2..8 {
            for mode in 0..3 {
                var it = text_interner::Interner { max_syms: max_s, max_bytes: max_b, .. };
                var first: i64 = -1;
                let _ = text_interner::intern_text(it, "aa", first);
                let cand: const u8[:] = if mode == 0 { "aa" } else { if mode == 1 { "bb" } else { "cccc" } };
                let is_dup = mode == 0;
                let want = is_dup || (max_s >= 2 && cand.len <= max_b - 2);
                var sid: i64 = -1;
                let rc = text_interner::intern_text(it, cand, sid);
                var ok = true;
                if want {
                    var back: u8[>..] = [];
                    if rc != 0 || text_interner::lookup_text(it, sid, back) != 0 || back[..] != cand { ok = false; }
                    if is_dup && sid != 0 { ok = false; }
                    if !is_dup && sid != 1 { ok = false; }
                } else {
                    if rc == 0 || sid != -1 || it.count != 1 { ok = false; }
                }
                law(k, want, rc == 0, ok);
                k += 1;
            }
        }
    }
}
