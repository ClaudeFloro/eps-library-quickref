---
name: eps-library-quickref
description: >-
  Verified reference for building spacecraft electrical-power-system (EPS) models with the
  Chinese 供配电通用库 EPSLibrary in Sysplorer: real class names, port names, parameters that
  must be set, modelling conventions taken from the library source, and the traps that make a
  model compile but produce zero output. Use whenever a task mentions 配电 / 供配电 / 电源分系统 /
  母线 / 太阳电池阵 / 蓄电池 / 分流调节器 / 充放电调节器 / BDR / BCR / MEA / BEA / S3R / S4R, or
  whenever EPSLibrary components are to be wired up, checked or simulated.
metadata:
  short-description: EPSLibrary (供配电通用库 V1.0) class names, ports, parameters and pitfalls
  version: 1.1.0
  verified-against: Sysplorer 2026b, Modelica 4.0.0.TY.1, 供配电通用库 V1.0 (239 .mo, 245 classes checked 2026-12-11)
---

# EPSLibrary Quick Reference

供配电通用库 V1.0（航天器电源模型库）在 Sysplorer 中加载后，顶层包名是 **`EPSLibrary`**。
库源码里写的是 `within SPLibrary;`，但 Sysplorer 按目录名加载，**可用的全名一律以 `EPSLibrary.` 开头**。
`SPLibrary.xxx` 一定找不到。

## 硬规则

1. **不要自己重写库里已有的部件。** 题目说"用库里的部件"时，实例化 `EPSLibrary.*` 下的类；
   类名只能取自 `references/eps-catalog.md`，或先用 `lookup_class` 确认。写错一个字母就是 3041/3004 错误。
2. **端口名按部件族记，不要猜**（详见 `references/eps-catalog.md` 的端口列）：
   - 负载族（`ResistiveLoads` / `CapacitiveLoads` / `InductiveLoads` / `ComprehensiveLoads` / `MotorLoads`）：输入端是 **`in_p` / `in_n`**，没有输出端。
   - 双端部件（`BusbarFilters`、`ShuntRegulator`、`ChargeShuntRegulator`、`DischargeRegulator`）：**`in_p` / `in_n` / `out_p` / `out_n`**。
   - 太阳电池片 `SolarArray.Components.SolarCell_Std` 继承 `SupplyPort`，端口是 **`p` / `n`**，不是 `out_p` / `out_n`。
   - 太阳电池阵翼 `SolarArray.SolarArrayWing` 才是 **`out_p` / `out_n`**，另有信号输入 `G`（光照）、`ShieldTable`（遮挡率）、`SolarAngle`（入射角）和 `heatPort`。
   - 误差放大器 `MEA.MEA` / `BEA.BEA`：电学输入 `in_p` / `in_n`，信号输出 **`Vmea`** / **`Vbea`**。
   - 有损线缆 `Utilities.Line`：**`pin_p` / `pin_n`**（不是 `p` / `n`，也不是 `in_p` / `in_n`）。
   - **有 9 个类的端口是数组**（`ShuntRegulator`、`ChargeShuntRegulator`、`SolarArrayWing`、四个 `Converge`、
     `MEA_S3R`、`Environment`），必须逐路 `connect`，整体对接会漏端导致结果错。清单和写法见
     `references/eps-pitfalls.md` 的 P4。
3. **有量纲的量一律用物理量类型声明**，参数和变量都一样：`SI.Voltage`、`SI.Current`、`SI.Power`、
   `SI.Resistance`、`SI.Capacitance`、`SI.Inductance`、`SI.Time`、`SI.Temperature`、`SI.Irradiance`、
   `SI.Efficiency`、`SI.Charge`、`SI.Torque`、`SI.Inertia`。库本身就是这样写的（见
   `references/eps-conventions.md`）。无量纲的量（SOC、效率系数、损失系数、串并联数、开关标志）才用 `Real` / `Integer` / `Boolean`，
   并在描述字符串里说明。单位只写在注释里不算。
   - 本库源码用的是 MSL 3.2 的 `Modelica.SIunits`，**你自己写的代码用 MSL 4.0 的 `Modelica.Units.SI`**
     （`import SI = Modelica.Units.SI;`）。两者在当前会话里都能解析，不要混在同一行。
4. **每个声明都写中文描述字符串**，关键物理量在描述里写明符号约定（充电为正 / 放电为负）和非 SI 显示单位
   （`parameter SI.Temperature T0(displayUnit = "degC") = 298.15 "额定温度"`）。
5. **不要写 `uses(Modelica(version=...))` 注解。** 当前会话加载的是 `4.0.0.TY.1`，版本不符会弹出"模型库转换"
   对话框，阻塞后面所有工具调用。
6. **先 `check_model`，再 `simulate_model`，不要只凭"看起来对"就交答案。** 多端口部件接完后，
   回头数一遍每个电学回路的正负两端是否都接上了——漏一端往往检查能过、仿真能跑、结果是错的。 本库有多处"能编译但输出恒为 0"
   的坑，必须靠仿真结果判断，见 `references/eps-pitfalls.md`。
7. **测试模型写 `experiment` 注解**，并按题目给的 StopTime / Interval / Tolerance 写。

## 最小可用模板

母线 + 库内负载，这是绝大多数题的骨架：

```modelica
package E00_Demo
  model Test "阻性负载按时序表开关机"
    import SI = Modelica.Units.SI;
    Modelica.Electrical.Analog.Sources.ConstantVoltage bus(V = 42) "母线电压源";
    Modelica.Electrical.Analog.Basic.Ground ground;
    EPSLibrary.ResistiveLoads.Load_Resistor_Base load(
      Table_Main = {{0.0, 1, 15}, {8.0, 1, 45}},
      LineLoss = 0.02,
      Vin_Lowest = 20) "阻性负载";
  equation
    connect(bus.p, load.in_p);
    connect(load.in_n, bus.n);
    connect(bus.n, ground.p);
    annotation(experiment(StartTime = 0, StopTime = 30, Interval = 0.05, Tolerance = 1e-6));
  end Test;
end E00_Demo;
```

## 负载时序表 `Table_Main`

负载族共用一张三列表：**第一列时间点（s），第二列开关机信号（1 开 / 0 关），第三列该段的负载功耗（W）**。
表按阶梯保持，不插值；实际功耗 `Pact = 第三列 × (1 + LineLoss)`。
`{{0.0, 0, 0}, {10.0, 1, 30}}` 表示 0~10 s 关机、10 s 起开机并耗 30 W。
`Vin_Lowest` 是欠压门限：输入电压低于它时负载内部电阻被拉到极大值（等效断开），并在 1 s 后置 `isFault`。

## 读更多

| 需要 | 读 |
|---|---|
| 类全名、端口、关键参数、哪些类不可用 | `references/eps-catalog.md` |
| 库的建模约定（命名、物理量类型、描述、遥测输出） | `references/eps-conventions.md` |
| 能编译但结果错/恒为 0 的坑 | `references/eps-pitfalls.md` |
| 可直接改的完整例子 | `templates/eps-examples.md` |
