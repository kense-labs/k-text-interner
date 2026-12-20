import std;
import text_interner from "..";

fn main() {
    var it = text_interner::Interner { max_syms: 2, max_bytes: 8, .. };
    var id0:    i64 = -1;
    var id1:    i64 = -1;
    var id_dup: i64 = -1;
    // 01: unique + deduplicated intern
    assert(text_interner::intern_text(it, "foo", id0) == 0 && id0 == 0);
    assert(text_interner::intern_text(it, "bar", id1) == 0 && id1 == 1);
    assert(text_interner::intern_text(it, "foo", id_dup) == 0 && id_dup == 0 && it.count == 2);

    // 02: table full rejects new string but keeps existing intact
    var id2: i64 = -1;
    let rc_full = text_interner::intern_text(it, "baz", id2);
    assert(rc_full == 2 && id2 == -1 && text_interner::interner_diagnostic(rc_full) == "symbol table full");

    // 03: resolve stored symbols
    var txt: u8[>..] = [];
    assert(text_interner::lookup_text(it, id1, txt) == 0 && txt[..] == "bar");

    // 04: invalid limits & arena byte budget exceeded
    var bad_it = text_interner::Interner { max_syms: 0, max_bytes: 8, .. };
    let rc_lim = text_interner::intern_text(bad_it, "a", id2);
    assert(rc_lim == 1 && text_interner::interner_diagnostic(rc_lim) == "invalid interner limits");
    var small_it = text_interner::Interner { max_syms: 4, max_bytes: 5, .. };
    assert(text_interner::intern_text(small_it, "hello", id2) == 0);
    let rc_mem = text_interner::intern_text(small_it, "x", id2);
    assert(rc_mem == 3 && text_interner::interner_diagnostic(rc_mem) == "arena byte budget exceeded");
    assert(text_interner::interner_diagnostic(0) == "ok");
    print("E2E OK");
}
