import std;
import doc_asciidoc from "..";

fn main() {
    var doc = doc_asciidoc::AsciiDoc { .. };
    let src = "= Guide\n:ver: 0.8.5\n== Install\nUse {ver}\n----\nk run\n----";
    assert(doc_asciidoc::parse_document(src, doc) == 0);
    assert(doc.title[..] == "Guide" && doc.sections == 2 && doc.attr_count == 1 && doc.resolved_refs == 1);

    let rc_u = doc_asciidoc::parse_document("= Guide\nUse {missing}", doc);
    assert(rc_u == 2 && doc_asciidoc::asciidoc_diagnostic(rc_u) == "undefined_attribute");
    assert(doc.resolved_refs == 1);
    print("E2E OK");
}
