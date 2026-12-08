# 多主 I²C 台架的校准归属与总线接续

开漏台架记录外接检定器和被测设备的拉低电平，释放由上拉形成高电平。 采集记录为本地合成数据。回放时钟周期为 `clk` 50 ns。

四列 `*_low=1` 表示该方拉低线路。`kind=0` 表示标定，1 表示读取参考，2 表示按原请求查证。`host_take` 表示上位机接收许可。器件七位地址为 0x48（标定器件）和 0x49（只读参考）。寄存器 0x10 选影子页，0x11 提交模式字，0x12 读取活动代与模式，0x20 读取一字节参考。下发提交需携带请求标记作为代号。

## 记录格式

- `arbitration-and-stretch`。两个控制来源的起始与部分线路相同，被测器件在后面独立拉长时钟。
- `cancel-while-held`。上位机在另一方占线并被拉长时取消一笔命令，随后以旧号发起查证。

`captures/` 中每行是所有信号在一次输入变化时的快照。第一列为相对起点的十进制 ns 数，其他各列按下表顺序用十六进制表示。未列出的时刻保持上一组值。时钟由波形台架自己产生。

| 信号 | 位宽 |
| --- | ---: |
| `reset` | 1 |
| `other_sda_low` | 1 |
| `other_scl_low` | 1 |
| `device_sda_low` | 1 |
| `device_scl_low` | 1 |
| `host_valid` | 1 |
| `kind` | 2 |
| `ticket` | 8 |
| `mode` | 8 |
| `host_take` | 1 |
| `cancel` | 1 |

## 离线运行

工具版本为 Icarus Verilog 11.0、Yosys 0.23，使用 GNU Make。输入记录的 VCD 和探针的综合网表默认写入 `out/`。

```sh
make trace CASE=arbitration-and-stretch
make synth
```

将 `CASE` 切换到另外一份采集记录即可独立回放。`trace` 显示原始线序和信号变化。`synth` 默认使用 `rtl/capture_tap.v` 的单拍输入探针。可指定 `TOP`、`RTL` 和 `OUT`，分别设置 Verilog 顶层、源码列表和输出目录。
