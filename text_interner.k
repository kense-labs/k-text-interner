namespace text_interner;
import std;
import .internal.text_interner_core;

struct Interner {
    max_syms:  i64     = 32,
    max_bytes: i64     = 512,
    count:     i64     = 0,
    offs:      i64[64] = [0; 64],
    lens:      i64[64] = [0; 64],
    arena:     u8[>..] = [],
}

fn interner_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid interner limits"; }
    if rc == 2 { return "symbol table full"; }
    return "arena byte budget exceeded";
}

fn intern_text(it: Interner&, s: const u8[:], sym_id: i64&) -> i64 {
    sym_id = -1;
    if it.max_syms < 1 || it.max_syms > 64 || it.max_bytes < 1 {
        return 1;
    }
    for i in it.count {
        if text_interner_core::span_eq(it.arena[..], it.offs[i], it.lens[i], s) {
            sym_id = i;
            return 0;
        }
    }
    if it.count >= it.max_syms {
        return 2;
    }
    if s.len > it.max_bytes - it.arena.len {
        return 3;
    }
    let id = it.count;
    it.offs[(id) & 63] = it.arena.len;
    it.lens[(id) & 63] = s.len;
    text_interner_core::push_slice(it.arena, s);
    it.count += 1;
    sym_id = id;
    return 0;
}

fn lookup_text(it: Interner&, sym_id: i64, out: u8[>..]&) -> i64 {
    if sym_id < 0 || sym_id >= it.count { return 1; }
    let off = it.offs[(sym_id) & 63];
    let len = it.lens[(sym_id) & 63];
    text_interner_core::push_slice(out, text_interner_core::_k_sub(it.arena[..], off, off + len));
    return 0;
}
