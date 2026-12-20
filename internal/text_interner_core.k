namespace text_interner_core;
import std;

fn span_eq(arena: const u8[:], off: i64, len: i64, s: const u8[:]) -> bool {
    if len != s.len { return false; }
    for i in len {
        if arena[off + i] != s[i] { return false; }
    }
    return true;
}

fn push_slice(dst: u8[>..]&, s: const u8[:]) {
    for i in s.len {
        dst.push(s[i]);
    }
}
