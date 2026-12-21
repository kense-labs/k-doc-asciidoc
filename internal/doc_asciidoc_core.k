namespace doc_asciidoc_core;

import std;

inline fn _k_find1(s: const u8[:], c: u8) -> i64 {
    for i in s.len { if s[i] == c { return i; } }
    return -1;
}
inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn count_eq(s: const u8[:]) -> i64 {
    var n: i64 = 0;
    while n < s.len && s[n] == 61 {
        n += 1;
    }
    return n;
}

inline fn find_attr_ref(line: const u8[:]) -> i64, i64, bool {
    let a = _k_find1(line, 123);
    if a < 0 {
        return 0, 0, false;
    }
    let b = _k_find1(_k_sub(line[..], a + 1, line.len), 125);
    if b <= 0 {
        return 0, 0, false;
    }
    return a + 1, a + 1 + b, true;
}
