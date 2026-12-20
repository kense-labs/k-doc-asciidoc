# k-doc-asciidoc

K0257 · 技术文档解析 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

AsciiDoc 文档解析，支持 = 标题、:attr: value 属性定义、{attr} 属性引用校验与 ---- 代码块配对。

## 架构与安装

根门面 [`doc_asciidoc.k`](doc_asciidoc.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import doc_asciidoc;`：

```sh
k add kense-labs/k-doc-asciidoc --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](doc_asciidoc.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖文档标题、属性定义、未定义属性引用与闭合/未闭合 ---- 块共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
