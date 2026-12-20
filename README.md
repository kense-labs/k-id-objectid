# k-id-objectid

K0188 · 文档数据库标识 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 [BSON ObjectId](https://www.mongodb.com/docs/manual/reference/bson-types/#objectid) 解析 12 原始字节或 24 位十六进制，写出秒、进程随机段及 24 位计数器。每进程调用 initialize 初始化一个生成器，PID 变化后要求重新初始化。未保证多实例、计数回绕或任意线程交错下的唯一性。

## 架构与安装

公开接口与实现位于 [`id_objectid.k`](id_objectid.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import id_objectid;`：

```sh
k add kense-labs/k-id-objectid --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](id_objectid.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：六个秒值、六个计数器和三类非法字符位置及正常输入，对照手写分段表检查字段、规范文本及失败保留。端到端另测大写、二进制、未初始化、系统熵、非法时间和计数回绕。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
