# EPSLibrary 的坑（能编译，但结果不对）

每一条都在 Sysplorer 2026b + MSL 4.0.0.TY.1 下实测过。这些问题 `check_model` 不会报错，
只有仿真并看数值才能发现，所以**交答案前必须仿真一次，并确认关键量不是 0、不是常值**。

## P1　`SolarCell_Std` 的电池片面积默认值几乎为 0

`SolarArray.Components.SolarCell_Std` 的 `SolarCellArea` 默认值是 `1e-4`（单位 cm²），
短路电流 `Isc = Isc_Density * SolarCellArea * Ki_Equal` 因此约等于 0。
不设这个参数时模型能检查通过、能仿真，但输出电压电流恒为 0。

典型规格：4×6 cm 片用 `SolarCellArea = 24`，3×4 cm 片用 `12`，4×8 cm 片用 `32`。

## P2　太阳电池片 / 电池阵翼的 `heatPort` 必须接

`SolarCell_Std`、`SolarArrayWing` 内部的 `Iph_Calculate`、`Diode`、`HeatingResistor` 都是
`useHeatPort = true`。热端口悬空时模型照样能编译，但光生电流算不出来，输出恒为 0。
接一个 `Modelica.Thermal.HeatTransfer.Sources.FixedTemperature`（例如 `T = 298.15`）即可。

## P3　`Battery.Components.SOC` 的容量上限没有乘并联数

```modelica
SI.Charge Max = Q0 * 3600;                  // 上限没有 * Np
limIntegrator(outMax = Max, y_start = SOCini * Q0 * Np * 3600);
```
`Np > 1` 时初值就已经超过上限，积分器被钳住，**`SOC` 会恒等于初值不变**。
`Np = 1` 时正常。需要并联多组时，自己换算容量（把 `Q0` 乘上并联数、`Np` 保持 1），不要直接写 `Np = 2`。

另外 `SOC` 的输入 `u` 是电流：放电要让 SOC 下降，就得送**负**电流，
即电流传感器读数经 `Modelica.Blocks.Math.Gain(k = -1)` 再接 `soc.u`。

## P4　数组端口：接错会报 3801，接漏会算错

库里有 9 个类的端口是**数组**，长度由一个 Integer 参数决定。把数组端口当标量接，
检查时报 3801「一边为标量，一边为数组」；而整体数组对接虽然能通过检查，
却容易漏掉回路里的某一端，**仿真能跑完但结果不对**。

| 类 | 数组端口 | 长度参数（默认） | 标量端口 |
|---|---|---|---|
| `ShuntRegulator.ShuntRegulator` | `in_p[N]`、`in_n[N]` | `N` = 15 | `out_p`、`out_n` |
| `ChargeShuntRegulator.ChargeShuntRegulator` | `in_p[N]`、`in_n[N]` | `N` = 15 | `out_p`、`out_n` |
| `SolarArray.SolarArrayWing` | `out_p[N]`、`out_n[N]`、`ShieldTable[N]` | `N` = 5 | `G`、`SolarAngle`、`heatPort` |
| `SolarArray.Components.Converge` | `in_p[N]`、`in_n[N]` | `N` = 5 | `out_p`、`out_n` |
| `ShuntRegulator.Components.Converge` | 同上 | `N` = 5 | 同上 |
| `ChargeShuntRegulator.Components.Converge` | 同上 | `N` = 5 | 同上 |
| `Utilities.Converge` | 同上 | `N` = 5 | 同上 |
| `MEA.MEA_S3R` | `Vshunt[N]` | `N` = 8 | `Vmea` |
| `Environment.Environment` | `ShieldRate[N_SubArray]`、`ShieldRateInput[N_SubArray]` | `N_SubArray` = 15 | — |

**逐路连，别整体连。** 整体连是合法 Modelica，但一旦某一端漏接就静默算错：

```modelica
// 对：逐路接，正负两端都接全
for i in 1:N loop
  connect(wing.out_p[i], converge.in_p[i]);
  connect(converge.in_n[i], wing.out_n[i]);
end for;
connect(converge.out_p, busLoad.p);
connect(busLoad.n, converge.out_n);     // 这一句漏掉 → 回路只经地闭合，电流路径不对
connect(busLoad.n, ground.p);
```

```modelica
// 错：整体连，且 converge.out_n 悬空
connect(wing.out_p, converge.in_p);
connect(converge.in_n, wing.out_n);
connect(converge.out_p, busLoad.p);
connect(busLoad.n, ground.p);           // 检查能过，仿真能跑，结果是错的
```

`Converge` 内部把 `in_p[i]` 全部并到标量 `out_p`、`in_n[i]` 全部并到标量 `out_n`，
所以**汇流的负端必须接回电源负端**，不能只靠接地。

两种写法实测对比（4 分阵、1360 W/m²、0 遮挡、0 入射角、100 V 母线，均通过检查且仿真跑完）：

| | `wing.PowerToBus` | `wing.I_SolarArray_Total` |
|---|---|---|
| 逐路接、负端接回 | 2299.92 W | −22.999 A |
| 整体接、负端悬空 | 280.70 W | 1.1e-16 A（电流为 0） |

错的那种检查通过、仿真正常结束、不报任何错，只是电流恒为 0。**只有看仿真结果才能发现。**

### 数组长度的参数也要跟着改

`SolarArrayWing` 的 `Ns[N]`、`Np_SubArray_4_6[N]` 默认值是写死的 5 元素数组
（`{22, 22, 21, 21, 21}`、`{9, 5, 9, 5, 4}`）。只改 `N` 不改它们，报 2692
「组件数组大小为 [4]，而变型表达式的数组大小为 [5]」：

```modelica
EPSLibrary.SolarArray.SolarArrayWing wing(
  N = 4,
  Ns = {22, 22, 21, 21},            // 必须同时给，长度 = N
  Np_SubArray_4_6 = {9, 5, 9, 5});  // 同上
```

`Np_SubArray_3_4` / `Np_SubArray_4_8` 的默认值是 `zeros(N)`，会自动跟着 `N` 变，不用管。
`ShuntRegulator` 同理：`N`、`ShuntStartPoint[N]`、`ShuntEndPoint[N]` 三者长度必须一致。

## P5　MSL 4.0 下不可用的类

`Modelica.Blocks.Tables.CombiTable1D` / `CombiTable2D` 在 MSL 4.0 中已更名为 `CombiTable1Ds` / `CombiTable2Ds`，
所以引用它们的库内类检查失败，**不能用**：

- `Battery.Li_Battery`、`Battery.BatteryGroup`、`Battery.Components.VoltageTranslator2`
- `MEA.MEA_S4R`、`System.System_S3R`、`System.System_S4R`、`System.model1`
- `Utilities.CDCapacity_Cal`、`SolarArray.Components.SolarCell`（旧版，用 `SolarCell_Std` 代替）
- `BusbarFilters.Example.BusbarFilters_Test`（示例用了 MSL 3.2 的 `Sine(freqHz=...)`，4.0 里参数名是 `f`）

需要蓄电池组时用 `Battery.Components.SOC` + `Battery.Components.VoltageTranslator` 自己组装。

## P6　`MEA` 的标度是写死的

```modelica
Vmea = 40 * (Vb / 20 - 4.875);
```
母线电压 `Vb` 要落在约 **97.5 V ~ 103.5 V** 才能让 `Vmea` 落进分流调节器的工作区（典型 6.8 ~ 8.4）。
在 29.5 V 或 42 V 母线上接 `MEA`，输出会远远超出调节区，分流器要么全开要么全关。
低压母线场景不要用 `MEA`，直接给调节器送信号。

## P7　`DischargeRegulator` 是"误差信号低于门限才投入"

`threshold = 3.67`：`Vmea < threshold` 时 BDR 才导通，把输入升压到 `Vout_datum`（默认 103 V）。
`Vmea` 一直高于门限时输出恒为 0，这不是建模错误，是工况不对。

## P8　旧版 MSL 的参数名

库源码是 MSL 3.2 写的，**你自己写的代码要用 MSL 4.0 的名字**：

| MSL 3.2（库里能看到） | MSL 4.0（你要写的） |
|---|---|
| `Modelica.SIunits.Xxx` | `Modelica.Units.SI.Xxx` |
| `Sine(freqHz = 50)` | `Sine(f = 50)` |
| `Modelica.Blocks.Tables.CombiTable1D` | `Modelica.Blocks.Tables.CombiTable1Ds` |

## P9　感性负载直接挂恒压源，电流会一直涨

`InductiveLoads.Load_Inductor_Base` 内部是"可变电阻 + 电感"，电感支路直接跨在理想电压源上时
没有限流，`Current` 会随时间线性增长（实测 20 s 到 4e3 A 量级，换参数只改变斜率）。
`PowerLoss` 仍是对的。要做感性负载场景，就串一段 `Utilities.Line` 或电阻，不要直接挂 `ConstantVoltage`。

## P10　容性负载的合闸冲击

容性负载刚投入时电流尖峰可达几百安（接理想电压源时甚至是 1e6 A 量级）。
这是模型本身的行为，不是发散；不要为了"看起来正常"去改电容或加限流，
那样和参考曲线就对不上了。
