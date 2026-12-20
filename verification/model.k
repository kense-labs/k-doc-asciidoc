import std;
import doc_asciidoc from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for def_attr in 2 {
        for use_ref in 2 {
            for has_list in 2 {
                for close_list in 2 {
                    var s = str("= Doc\n");
                    if def_attr == 1 { s.append(":k: v\n"); }
                    if use_ref == 1 { s.append("see {k}\n"); }
                    if has_list == 1 {
                        s.append("----\ncode\n");
                        if close_list == 1 { s.append("----\n"); }
                    }
                    let expected = (use_ref == 0 || def_attr == 1) && (has_list == 0 || close_list == 1);
                    var doc = doc_asciidoc::AsciiDoc { .. };
                    let rc = doc_asciidoc::parse_document(s[..], doc);
                    let actual = rc == 0;
                    let post = if expected {
                        doc.title[..] == "Doc" && doc.resolved_refs == use_ref
                    } else {
                        doc.sections == 0 && rc != 0
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}
