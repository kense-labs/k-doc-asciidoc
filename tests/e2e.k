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

    // CRLF, plain text, incomplete brace, bad attribute syntax, unclosed listing & diagnostics
    var d2 = doc_asciidoc::AsciiDoc { .. };
    assert(doc_asciidoc::parse_document("= T\r\nplain line\nbrace {open\n", d2) == 0);
    assert(doc_asciidoc::parse_document(":badattr\n", d2) == 3);
    assert(doc_asciidoc::parse_document(":k: 01234567890123456789012345678901234567890123456789012345678901234\n", d2) == 3);
    assert(doc_asciidoc::parse_document("----\nunclosed", d2) == 1);
    assert(doc_asciidoc::asciidoc_diagnostic(0) == "ok");
    assert(doc_asciidoc::asciidoc_diagnostic(1) == "unclosed_listing_block");
    assert(doc_asciidoc::asciidoc_diagnostic(3) == "invalid_attribute_syntax");
    assert(doc_asciidoc::find_attr(doc, "ver") == 0);
    assert(doc_asciidoc::find_attr(doc, "none") == -1);
    var av = str("");
    assert(doc_asciidoc::get_attr(doc, "ver", av) && av == "0.8.5");
    assert(!doc_asciidoc::get_attr(doc, "none", av));
    assert(doc_asciidoc::is_valid_asciidoc(src) && !doc_asciidoc::is_valid_asciidoc("----\nunclosed"));
    var exp = str("");
    assert(doc_asciidoc::expand_attrs(doc, "v={ver}!", exp) == 1 && exp == "v=0.8.5!");
    assert(doc_asciidoc::expand_attrs(doc, "v={missing}", exp) == -1);
    print("E2E OK");
}
