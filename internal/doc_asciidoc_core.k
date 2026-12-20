namespace doc_asciidoc_core;

import std;

fn count_eq(s: const u8[:]) -> i64 {
    var n: i64 = 0;
    while n < s.len && s[n] == 61 {
        n += 1;
    }
    return n;
}

fn find_attr_ref(line: const u8[:]) -> i64, i64, bool {
    let a = find(line, "{");
    if a < 0 {
        return 0, 0, false;
    }
    let b = find(line[a + 1..], "}");
    if b <= 0 {
        return 0, 0, false;
    }
    return a + 1, a + 1 + b, true;
}
