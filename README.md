# k-id-objectid

K0188 · 文档数据库标识 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 [BSON ObjectId](https://www.mongodb.com/docs/manual/reference/bson-types/#objectid) 解析 12 原始字节或 24 位十六进制，写出秒、进程随机段及 24 位计数器。每进程调用 initialize 初始化一个生成器，PID 变化后要求重新初始化。未保证多实例、计数回绕或任意线程交错下的唯一性。

## 使用与验证

在消费项目运行 `k add kense-labs/k-id-objectid` 和 `k lock`，然后在源码中使用 `import id_objectid;`。

[实现](id_objectid.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

六个秒值、六个计数器和三类非法字符位置及正常输入，对照手写分段表检查字段、规范文本及失败保留。端到端另测大写、二进制、未初始化、系统熵、非法时间和计数回绕。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
