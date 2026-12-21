# 技术文档解析接口草案

建议导入名为 `doc_asciidoc`。以下为讨论用伪签名，未承诺 K ABI。

```text
parse_document(src, out) -> i64
find_attr(d, k) -> i64
has_attr(d, k) -> bool
get_attr(d, k, out) -> bool
is_valid_asciidoc(src) -> bool
expand_attrs(d, text, out) -> i64
asciidoc_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 文档内容与解析选项，首个夹具使用「为技术文档解析构造最小有效文档内容与解析选项，调用 parse_document。对照组覆盖多层节点、空文档和转义字符」 |
| 成功 | 返回节点树或转换结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。非法闭合或重复键必须可定位 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
