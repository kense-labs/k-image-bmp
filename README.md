# k-image-bmp

K1406 · 位图格式 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

纯 K BMP/DIB 位图头解析器，校验 BM 签名、40 字节 DIB 头、支持自顶向下负高度与 1/4/8/24/32 bpp，并计算 4 字节对齐行步长。

## 架构与安装

根门面 [`image_bmp.k`](image_bmp.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import image_bmp;`：

```sh
k add kense-labs/k-image-bmp --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](image_bmp.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：宽度、正负高度、位深 bpp 与像素区长度共 32 组 BMP 边界验证。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
