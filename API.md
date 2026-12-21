# 记录转表格接口草案

建议导入名为 `json_table`。以下为讨论用伪签名，未承诺 K ABI。

```text
records_to_rows(src, out) -> i64
find_col(t, name) -> i64
header(t, col) -> const u8[:]
has_cell(t, row, col) -> bool
get_cell(t, row, col) -> const u8[:]
get_cell_by_name(t, row, col_name) -> const u8[:]
to_csv(t, out) -> i64
table_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 文档节点与选项，首个夹具使用「为记录转表格构造最小有效文档节点与选项，调用 records_to_rows。对照组覆盖对象、数组、空值和 Unicode 键」 |
| 成功 | 返回节点或结构化错误，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。嵌套超限时终止并报告路径 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
