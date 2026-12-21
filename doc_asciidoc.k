namespace doc_asciidoc;

import std;
import .internal.doc_asciidoc_core;

struct Attr {
    key: u8[..31] = "",
    val: u8[..63] = "",
}

struct AsciiDoc {
    title:         u8[..63] = "",
    attrs:         Attr[16] = [Attr { .. }; 16],
    attr_count:    i64      = 0,
    sections:      i64      = 0,
    resolved_refs: i64      = 0,
}

inline fn asciidoc_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 {
        return "ok";
    }
    if rc == 1 {
        return "unclosed_listing_block";
    }
    if rc == 2 {
        return "undefined_attribute";
    }
    return "invalid_attribute_syntax";
}

inline fn find_attr(d: AsciiDoc&, k: const u8[:]) -> i64 {
    for i in d.attr_count {
        if d.attrs[(i) & 15].key[..] == k {
            return i;
        }
    }
    return -1;
}

inline fn has_attr(d: AsciiDoc&, k: const u8[:]) -> bool {
    return find_attr(d, k) >= 0;
}

inline fn get_attr(d: AsciiDoc&, k: const u8[:], out: u8[>..]&) -> bool {
    out.clear();
    let idx = find_attr(d, k);
    if idx < 0 { return false; }
    out.append(d.attrs[idx & 15].val[..]);
    return true;
}

fn parse_document(src: const u8[:], out: AsciiDoc&) -> i64 {
    var next = AsciiDoc { .. };
    var in_listing = false;
    for raw in split(src, '\n') {
        var line = raw;
        if line.len > 0 && line[line.len - 1] == 13 {
            line = doc_asciidoc_core::_k_sub(line[..], 0, line.len - 1);
        }
        if line == "----" {
            in_listing = !in_listing;
            continue;
        }
        if in_listing {
            continue;
        }
        if line.len > 2 && line[0] == 58 {
            let k, rest, ok = split_once(doc_asciidoc_core::_k_sub(line[..], 1, line.len), ':');
            if !ok || k.len == 0 || k.len > 31 {
                return 3;
            }
            let v = trim(rest);
            if v.len > 63 || next.attr_count >= 16 {
                return 3;
            }
            next.attrs[(next.attr_count) & 15] = Attr { key: k, val: v };
            next.attr_count += 1;
            continue;
        }
        let eq = doc_asciidoc_core::count_eq(line);
        if eq >= 1 && eq <= 5 && eq < line.len && line[eq] == 32 {
            let t = doc_asciidoc_core::_k_sub(line[..], eq + 1, line.len);
            if eq == 1 && next.title.len == 0 && t.len <= 63 {
                next.title = t;
            }
            next.sections += 1;
            continue;
        }
        let rs, re, has_ref = doc_asciidoc_core::find_attr_ref(line);
        if has_ref {
            let found = has_attr(next, doc_asciidoc_core::_k_sub(line[..], rs, re));
            if !found {
                return 2;
            }
            next.resolved_refs += 1;
        }
    }
    if in_listing {
        return 1;
    }
    out.title = next.title[..];
    for i in next.attr_count {
        out.attrs[i & 15] = next.attrs[i & 15];
    }
    out.attr_count = next.attr_count;
    out.sections = next.sections;
    out.resolved_refs = next.resolved_refs;
    return 0;
}

inline fn is_valid_asciidoc(src: const u8[:]) -> bool {
    var doc = AsciiDoc { .. };
    return parse_document(src, doc) == 0;
}

fn expand_attrs(d: AsciiDoc&, text: const u8[:], out: u8[>..]&) -> i64 {
    out.clear();
    var expanded: i64 = 0;
    var i: i64 = 0;
    let n = text.len;
    while i < n {
        if text[i] == 123 {
            var j = i + 1;
            while j < n && text[j] != 125 && text[j] != 123 {
                j += 1;
            }
            if j < n && text[j] == 125 && j > i + 1 {
                let idx = find_attr(d, text[i + 1..j]);
                if idx < 0 { return -1; }
                out.append(d.attrs[idx & 15].val[..]);
                expanded += 1;
                i = j + 1;
                continue;
            }
        }
        out.push(text[i]);
        i += 1;
    }
    return expanded;
}
