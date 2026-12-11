# EPSLibrary 的建模约定

从库的 239 个 `.mo`、2712 条声明统计提炼（统计口径见 `plan/eps_conventions.md`）。
写新部件、或扩展库里的部件时按这些约定写，生成的代码才和库风格一致。

## 1　物理量与单位

**有量纲的量一律用物理量类型声明，参数和变量都一样。** 库里最常用的类型（按出现次数）：
`Power` 223、`Voltage` 153、`Time` 95、`Current` 77、`Efficiency` 49、`Temperature` 35、
`Irradiance` 34、`Resistance` 31、`Area` 23，另有 `Capacitance`、`Inductance`、`Charge`、`Torque`、`Inertia`。

```modelica
import SI = Modelica.Units.SI;                      // 你写的代码用 MSL 4.0 的路径
parameter SI.Voltage Voc = 2.71 "开路电压";
parameter SI.Irradiance G_Ref = 1353 "单位面积的太阳辐射功率";
parameter SI.Resistance Rs0 = 0.00587 "串联电阻";
SI.Power P_batt "总充放电功率，充电为正，放电为负";
```

库源码写的是 MSL 3.2 的 `Modelica.SIunits`，别照抄；也别在一个文件里混用两种路径。

无量纲的量（SOC、损失系数 `Kv` / `Ki`、串并联数 `Ns` / `Np`、效率因子、开关标志）用 `Real` / `Integer` /
`Boolean`，并在描述字符串里说清楚。单位只写在注释里不算数。

非 SI 的习惯单位用 `displayUnit`，不要在描述里写一个和类型冲突的单位：

```modelica
parameter SI.Temperature T0(displayUnit = "degC") = 298.15 "额定温度";
parameter SI.Time Time_SCE(displayUnit = "s") = 0 "短路故障生效时间";
```

功率、电流这类有方向的量，在描述里写明符号约定（"充电时为正，放电时为负"）。
不要用 `abs()` 掩盖方向——库里有 24 处这样写，是反面例子。

## 2　命名

- 电学端口：`PositivePin` 以 `p` 结尾、`NegativePin` 以 `n` 结尾。单端部件 `p` / `n`，
  双端部件 `in_p` / `in_n`（左 / 输入侧）与 `out_p` / `out_n`（右 / 输出侧）。库内 75/75 个 Pin 都守这条。
- 热端口统一叫 `heatPort`，类型 `Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_a`。
- 参数名用"物理符号 + 下标后缀"：`Voc`、`Vmp`、`Rs0`、`Isc_Density`、`Temp_Ref`、`Vin_Lowest`、
  `SOCini`、`Q_Rate`、`Eta_Discharge`。库里 64% 的参数名以物理符号开头。

## 3　每个部件暴露遥测量

库里每个部件都把端口电压、电流、功率写成显式 `output`，供上层直接观察：

```modelica
output SI.Power PowerLoss = variableresistor.LossPower "负载功率";
output SI.Voltage Voltage = Vin "输入电压";
output SI.Current Current = abs(in_p.i) "输入电流";
```

写新部件时照做：至少给出功率、电压、电流三个遥测量，必要时加 `Boolean` 故障标志
（用 `when` 条件触发，如欠压告警）。

## 4　描述与分组

- 每个 `parameter` 都要有默认值和中文描述字符串；表格类参数要在描述里写清每一列的含义
  （库里的 `Table_Main` 就是这么写的）。
- 参数用 `annotation(Dialog(tab = "...", group = "..."))` 分组；可选功能用 `Boolean` 开关 +
  `Dialog(enable = 开关名)`。
- 离散选项（电池类型、电池规格、母线电压档、工作模式）用 `enumeration` 放在 `Components/Type` 包里，
  不要用字符串或整数编码。库里有 18 个这样的 `type`。
- 每个 `model` / `package` 写类描述字符串。

## 5　方程写法

先把端口量转成具名变量，再写物理方程：

```modelica
equation
  V = p.v - n.v;          // 端电压
  i = -p.i;               // 流出电流
  P = i * V;              // 输出功率
```

不要在方程或子组件修饰里写死物理值（电阻、3600 这类换算系数），改成具名 `parameter`
或用 `Modelica.Constants`。不连续切换用 `noEvent` / `when` 明确处理。

## 6　包结构与测试

```
<Device>/<Device>.mo              主模型
<Device>/Components/              子模型、端口模板
<Device>/Example/<Device>_Test.mo 测试模型
<Device>/package.mo               extends Modelica.Icons.Package + 描述字符串
```

测试模型 `extends Modelica.Icons.Example`，用 MSL 的源（`ConstantVoltage`、`SignalVoltage`、
`Ground`、`Step`、`Trapezoid`、`FixedTemperature`）驱动被测部件，并写
`annotation(experiment(StartTime = ..., StopTime = ..., Interval = ..., Tolerance = ...))`。
