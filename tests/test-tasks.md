# 测试题（10 道，配电库建模）

每题要求调用 `EPSLibrary.*` 下的现成部件搭测试模型，在 Sysplorer 中加载、检查、仿真，
并与 `curves/` 下的参考曲线比对（允许 0.1% 时移，最大相对误差 <2% 为严格吻合，<5% 判为正确）。
参考答案在 `answers/`，机器可读的题面在 `tasks_eps.jsonl`。

| 题号 | 场景 | 观察信号 |
|---|---|---|
| `E01_ResistiveLoad` | 用 EPSLibrary 的阻性负载部件搭一个母线供电场景 | `load.Voltage`、`load.Current`、`load.PowerLoss` |
| `E02_CapacitiveLoadLine` | 容性负载经一段有损线缆接到母线 | `load.Voltage`、`load.Current`、`load.PowerLoss` |
| `E03_RLCLoad` | 综合负载（RLC 串联）接 42 V 母线 | `load.Voltage`、`load.Current`、`load.PowerLoss` |
| `E04_BusbarFilter` | 用 EPSLibrary 的母线滤波器抑制母线纹波 | `filter.out_p.v`、`rload.i` |
| `E05_MeaShunt` | S3R 母线调节：主误差放大器采样母线电压，驱动 3 路分流调节器。 | `mea.Vmea`、`mea.Vb`、`rload.i` |
| `E06_DischargeRegulator` | 放电调节器在母线误差信号下降时投入 | `bdr.PowerOut`、`bdr.out_p.v`、`busLoad.i` |
| `E07_MotorLoad` | 直流电机负载挂在 42 V 母线上 | `motor.Current`、`motor.PowerLoss`、`motor.Voltage` |
| `E08_SolarCell` | 太阳电池串在光照阶跃下向电阻负载供电 | `cell.p.v`、`rload.i` |
| `E09_SolarWing` | 太阳电池阵翼在梯形光照下向 167 V 母线供电 | `wing.PowerToBus`、`wing.I_SolarArray_Total`、`wing.Power_SolarGen` |
| `E10_BatterySOC` | 蓄电池组放电：电流积分得到荷电状态，再由荷电状态查表得到组端电压。 | `soc.SOC`、`translator.V`、`load.Current` |

## 题面全文

### E01_ResistiveLoad

用 EPSLibrary 的阻性负载部件搭一个母线供电场景：
- 29.5 V 恒压源 bus（Modelica.Electrical.Analog.Sources.ConstantVoltage）作为母线，bus.n 接地 ground；
- 阻性负载 load 取自 EPSLibrary 的阻性负载类，正端 in_p 接 bus.p，负端 in_n 接 bus.n；
- load 的开关机时序表设为 {{0.0, 0, 0}, {10.0, 1, 30}, {40.0, 0, 0}, {60.0, 1, 50}}（三列依次是时间点、开关机信号、负载功耗 W），
  线路损耗取 0.05，最低输入电压取 18 V。
仿真 0~100 s，输出间隔 0.1 s，Tolerance 1e-6。
观察：load.Voltage、load.Current、load.PowerLoss。

参考答案：[`answers/E01_ResistiveLoad.mo`](answers/E01_ResistiveLoad.mo)　参考曲线：[`curves/E01_ResistiveLoad.csv`](curves/E01_ResistiveLoad.csv)

### E02_CapacitiveLoadLine

容性负载经一段有损线缆接到母线：
- 29.5 V 恒压源 bus（ConstantVoltage），bus.n 接地 ground；
- 线缆 line 用 EPSLibrary 中"有功率损耗的连接线"部件，线缆长度 20、单位长度电阻 0.002；bus.p 接线缆正端，线缆负端接负载正端 in_p；
- 容性负载 load 取自 EPSLibrary 的容性负载类，开关机时序表 {{0.0, 0, 0}, {5.0, 1, 40}, {30.0, 0, 0}}，
  RC 部分电容取 0.01、并联电阻和串联电阻都取 0.01，最低输入电压 18 V；load.in_n 接 bus.n。
仿真 0~50 s，输出间隔 0.05 s，Tolerance 1e-6。
观察：load.Voltage、load.Current、load.PowerLoss。

参考答案：[`answers/E02_CapacitiveLoadLine.mo`](answers/E02_CapacitiveLoadLine.mo)　参考曲线：[`curves/E02_CapacitiveLoadLine.csv`](curves/E02_CapacitiveLoadLine.csv)

### E03_RLCLoad

综合负载（RLC 串联）接 42 V 母线：
- 42 V 恒压源 bus（ConstantVoltage），bus.n 接地 ground；
- 负载 load 取自 EPSLibrary 的 RLC 串联综合负载类，in_p 接 bus.p、in_n 接 bus.n；
- load 的开关机时序表 {{0.0, 0, 0}, {2.0, 1, 60}, {20.0, 1, 120}}，RLC 部分电阻取 500、电感取 0.002、电容取 0.002，最低输入电压 18 V。
仿真 0~40 s，输出间隔 0.04 s，Tolerance 1e-6。
观察：load.Voltage、load.Current、load.PowerLoss。

参考答案：[`answers/E03_RLCLoad.mo`](answers/E03_RLCLoad.mo)　参考曲线：[`curves/E03_RLCLoad.csv`](curves/E03_RLCLoad.csv)

### E04_BusbarFilter

用 EPSLibrary 的母线滤波器抑制母线纹波：
- 正弦信号源 ripple（Modelica.Blocks.Sources.Sine），幅值 2、频率 50 Hz、偏置 42，接到受控电压源 src（SignalVoltage）的信号端；src.n 接地 ground；
- src.p 经串联电阻 rs（R = 0.05）接滤波器输入正端 in_p，滤波器输入负端 in_n 接 src.n；
- 滤波器 filter 取自 EPSLibrary 的母线滤波器类，滤波电容取 20、初始电压取 42；
- 滤波器输出端 out_p、out_n 之间接负载电阻 rload（R = 10）。
仿真 0~0.5 s，输出间隔 0.0002 s，Tolerance 1e-6。
观察：filter.out_p.v、rload.i。

参考答案：[`answers/E04_BusbarFilter.mo`](answers/E04_BusbarFilter.mo)　参考曲线：[`curves/E04_BusbarFilter.csv`](curves/E04_BusbarFilter.csv)

### E05_MeaShunt

S3R 母线调节：主误差放大器采样母线电压，驱动 3 路分流调节器。
- 分流路数 N = 3；
- 3 个太阳阵等效源 sa[N]（ConstantVoltage，每个 120 V），各自串联内阻 rsa[N]（每个 2 Ω），接到分流调节器的输入端口；
  注意分流调节器的输入端口是数组，第 i 路接第 i 个源；每个 sa[i].n 接地 ground；
- 分流调节器 shunt 取自 EPSLibrary 的分流调节器类，路数设为 N，分流起始点 {7.0, 7.2, 7.4}、分流退出点 {6.8, 7.0, 7.2}；
- 主误差放大器 mea 取自 EPSLibrary 的主误差放大器类，采样母线（shunt 的输出正端），mea.in_n 接地，其输出接 shunt 的误差信号输入端；
- 母线负载 rload（R = 50 Ω）接在 shunt 输出正负端之间，shunt 输出负端接地。
仿真 0~2 s，输出间隔 0.002 s，Tolerance 1e-6。
观察：mea.Vmea、mea.Vb、rload.i。

参考答案：[`answers/E05_MeaShunt.mo`](answers/E05_MeaShunt.mo)　参考曲线：[`curves/E05_MeaShunt.csv`](curves/E05_MeaShunt.csv)

### E06_DischargeRegulator

放电调节器在母线误差信号下降时投入：
- 30 V 恒压源 battery（ConstantVoltage）代表蓄电池组，battery.n 接地 ground；
- 放电调节器 bdr 取自 EPSLibrary 的放电调节器类，投入门限取 3.67、输出电压基准取 103、放电效率取 0.95；
  battery.p 接 bdr 输入正端、bdr 输入负端接 battery.n；
- 母线误差放大器信号用斜坡 vmea（Modelica.Blocks.Sources.Ramp），初值 6，从 t=1 s 起在 8 s 内下降 4（height = -4），接 bdr 的误差信号输入端；
- bdr 输出端之间接母线负载电阻 busLoad（R = 60 Ω），bdr 输出负端接地。
仿真 0~12 s，输出间隔 0.01 s，Tolerance 1e-6。
观察：bdr.PowerOut、bdr.out_p.v、busLoad.i。

参考答案：[`answers/E06_DischargeRegulator.mo`](answers/E06_DischargeRegulator.mo)　参考曲线：[`curves/E06_DischargeRegulator.csv`](curves/E06_DischargeRegulator.csv)

### E07_MotorLoad

直流电机负载挂在 42 V 母线上：
- 42 V 恒压源 bus（ConstantVoltage），bus.n 接地 ground；
- 电机负载 motor 取自 EPSLibrary 的直流电机负载类，负载转矩取 40、转矩阶跃时刻取 2 s、负载转动惯量取 0.2；
  motor 的输入正负端分别接 bus.p 和 bus.n（机械端不另接部件）。
仿真 0~10 s，输出间隔 0.01 s，Tolerance 1e-6。
观察：motor.Current、motor.PowerLoss、motor.Voltage。

参考答案：[`answers/E07_MotorLoad.mo`](answers/E07_MotorLoad.mo)　参考曲线：[`curves/E07_MotorLoad.csv`](curves/E07_MotorLoad.csv)

### E08_SolarCell

太阳电池串在光照阶跃下向电阻负载供电：
- 光照强度用阶跃信号 g（Modelica.Blocks.Sources.Step），初值 0，t=1 s 跳到 1380，接到电池片的光照输入端；
- 电池片 cell 取自 EPSLibrary 的单体太阳能电池片（标准版）类，串联片数 22、并联数 9、电池片面积 24（单位 cm²）；
- 负载电阻 rload（R = 20 Ω）接在 cell 的电学输出端口之间，电池片负端接地 ground；
- 电池片温度用 Modelica.Thermal.HeatTransfer.Sources.FixedTemperature cellTemp（T = 298.15）接到电池片的热端口。
仿真 0~5 s，输出间隔 0.005 s，Tolerance 1e-6。
观察：cell.p.v、rload.i。

参考答案：[`answers/E08_SolarCell.mo`](answers/E08_SolarCell.mo)　参考曲线：[`curves/E08_SolarCell.csv`](curves/E08_SolarCell.csv)

### E09_SolarWing

太阳电池阵翼在梯形光照下向 167 V 母线供电：
- 分阵数 N = 5；
- 电池阵翼 wing 取自 EPSLibrary 的太阳电池阵翼类，分阵数设为 N，每个分阵串联片数 Ns = {22, 22, 21, 21, 21}，
  4*6 规格并联串数 {9, 5, 9, 5, 4}，3*4 规格并联串数 {0, 7, 0, 7, 6}；
- 光照强度用梯形信号 irradiance（Modelica.Blocks.Sources.Trapezoid），幅值 1380、width = 60、period = 95、startTime = 35，接 wing 的光照输入；
- 遮挡率用常值 shield[N]（每个 k = 0）接 wing 的遮挡输入，太阳入射角用常值 solarAngle（k = 15）接 wing 的入射角输入；
- 阵温用 FixedTemperature wingTemp（T = 298.15）接 wing 的热端口；
- wing 的电学输出接 EPSLibrary 的汇流部件 converge（路数 N），converge 的输出接受控电压源 busLoad（SignalVoltage），
  busLoad 的信号由常值 busLevel（k = 167）给出，busLoad.n 接地 ground。
仿真 0~190 s，输出间隔 0.1 s，Tolerance 1e-6。
观察：wing.PowerToBus、wing.I_SolarArray_Total、wing.Power_SolarGen。

参考答案：[`answers/E09_SolarWing.mo`](answers/E09_SolarWing.mo)　参考曲线：[`curves/E09_SolarWing.csv`](curves/E09_SolarWing.csv)

### E10_BatterySOC

蓄电池组放电：电流积分得到荷电状态，再由荷电状态查表得到组端电压。
- 荷电状态部件 soc 取自 EPSLibrary 蓄电池包的荷电状态计算类，并联数 1、容量 30 Ah、初始荷电状态 0.9；
- SOC-电压转换部件 translator 取自 EPSLibrary 蓄电池包的 SOC-V 转换类，单体串联数 24；
- 电池组等效电压源 pack（SignalVoltage）的信号由 translator 的输出给出，pack.n 接地 ground；
- pack.p 串联组内阻 packR（R = 0.08 Ω），再经电流传感器 currentSensor（Modelica.Electrical.Analog.Sensors.CurrentSensor）接到负载正端；
- 负载 load 取自 EPSLibrary 的阻性负载类，开关机时序表 {{0.0, 1, 300}, {1800.0, 1, 600}}，最低输入电压 60 V，load.in_n 接 pack.n；
- 放电电流使荷电状态下降：电流传感器读数经增益 discharge（Modelica.Blocks.Math.Gain，k = -1）再接到 soc 的输入端。
仿真 0~3600 s，输出间隔 1 s，Tolerance 1e-6。
观察：soc.SOC、translator.V、load.Current。

参考答案：[`answers/E10_BatterySOC.mo`](answers/E10_BatterySOC.mo)　参考曲线：[`curves/E10_BatterySOC.csv`](curves/E10_BatterySOC.csv)
