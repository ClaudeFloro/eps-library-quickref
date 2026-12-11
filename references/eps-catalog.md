# EPSLibrary 类目录（已在 Sysplorer 2026b + MSL 4.0.0.TY.1 下逐类检查）

全名一律以 `EPSLibrary.` 开头。下表只列检查通过、可直接实例化的类；
"输出"列是模型自带的 `output` 遥测量，可直接作为观察变量。

## 负载

| 类（省略 `EPSLibrary.` 前缀） | 说明 | 端口 | 主要参数 | 输出 |
|---|---|---|---|---|
| `CapacitiveLoads.Load_Capacitor_Base` | 容性负载 | PositivePin in_p, NegativePin in_n | `Table_Main`={{0.1, 1, 25}}, `Table_Backup`={{0.1, 0, 0.001}}, `LineLoss`=0.0, `Vin_Lowest`=18, `R1_r`=0.001, `R2_r`=0.001 | `PowerLoss`, `Voltage`, `Current` |
| `ComprehensiveLoads.Load_RLC_P_Base` | 综合负载,RLC并联 | PositivePin in_p, NegativePin in_n | `Table_Main`={{0.1, 1, 25}}, `Table_Backup`={{0.1, 0, 0.001}}, `LineLoss`=0.0, `Vin_Lowest`=18, `R1_r`=1000, `L1_l`=0.001 | `PowerLoss`, `Voltage`, `Current` |
| `ComprehensiveLoads.Load_RLC_S_Base` | 综合负载,RLC串联 | PositivePin in_p, NegativePin in_n | `Table_Main`={{0.1, 1, 25}}, `Table_Backup`={{0.1, 0, 0.001}}, `LineLoss`=0.0, `Vin_Lowest`=18, `R1_r`=1000, `L1_l`=0.001 | `PowerLoss`, `Voltage`, `Current` |
| `InductiveLoads.Load_Inductor_Base` | 感性负载 | PositivePin in_p, NegativePin in_n | `Table_Main`={{0.1, 1, 25}}, `Table_Backup`={{0.1, 0, 0.001}}, `LineLoss`=0.0, `Vin_Lowest`=18, `R1_r`=0.001, `R2_r`=0.001 | `PowerLoss`, `Voltage`, `Current` |
| `MotorLoads.Load_DCMotor_Base` | 直流电机负载 | Flange_a flange, PositivePin in_p, NegativePin in_n | `TLoad`=63.66, `tStep`=1.5, `JLoad`=0.15, `LineLoss`=0.0, `Vin_Lowest`=18 | `PowerLoss`, `Voltage`, `Current` |
| `ResistiveLoads.Components.CombiTimeTable_Integer` | — | RealOutput y | `table`={{0, 0, 0}, {60, 1…, `table1`=transpose({table[:…, `table2`=transpose({table[:… | — |
| `ResistiveLoads.Load_Resistor_Base` | 阻性负载 | PositivePin in_p, NegativePin in_n | `Table_Main`={{0.1, 1, 25}}, `Table_Backup`={{0.1, 0, 0.001}}, `LineLoss`=0.0, `Vin_Lowest`=18 | `PowerLoss`, `Voltage`, `Current` |

## 太阳电池阵

| 类（省略 `EPSLibrary.` 前缀） | 说明 | 端口 | 主要参数 | 输出 |
|---|---|---|---|---|
| `SolarArray.Components.Converge` | 汇流模型 | PositivePin in_p, NegativePin in_n, PositivePin out_p, NegativePin out_n | `N`=5 | — |
| `SolarArray.Components.Diode` | 等效二极管 | PositivePin p, NegativePin n, RealInput G | `Ki`=1, `Kv`=1, `G_ref`=1353, `Beta_v`=-0.0066, `Ns`=1, `Np`=1 | — |
| `SolarArray.Components.Iph_Calculate` | 光生电流计算模块 | RealInput G, RealOutput I | `Np`=1, `Tref`=298.15, `CT`=0.0024, `G_Ref`=1353, `Isc`=0.5 | — |
| `SolarArray.Components.SolarArray_SubArray` | 太阳能电池分阵模型 | RealInput G, HeatPort_a heatPort, PositivePin p, NegativePin n | `Ns`=69, `Np_SubArray_4_6`=11, `Np_SubArray_3_4`=0, `Np_SubArray_4_8`=0, `SolarCellType`=Components.Type.So…, `SolarCellArea`=(4 * 6 * Np_SubArr… | `Power_Out`, `Voltage`, `Iout` |
| `SolarArray.Components.SolarCell_Std` | 单体太阳能电池片 | RealInput G, RealOutput Data, HeatPort_a heatPort, PositivePin p, NegativePin n | `SolarCellType`=Components.Type.So…, `Np_SubArray_4_6`=1, `Np_SubArray_3_4`=0, `Np_SubArray_4_8`=0, `Voc`=2.43, `Vmp`=2.37 | — |
| `SolarArray.Components.SupplyPort` | 供电端口 | PositivePin p, NegativePin n | — | — |
| `SolarArray.SolarArrayWing` | 太阳电池阵翼 | PositivePin out_p, NegativePin out_n, RealInput G, RealInput ShieldTable, RealInput SolarAngle, HeatPort_a heatPort | `N`=5, `Ns`={22, 22, 21, 21, 2…, `Np_SubArray_4_6`={9, 5, 9, 5, 4}, `Np_SubArray_3_4`=zeros(N), `Np_SubArray_4_8`=zeros(N), `SolarCellType`=Components.Type.So… | `WorkFlag`, `PowerToBus`, `Power_SolarGen`, `V_SolarArray`, `I_SolarArray`, `I_SolarArray_Total` |

## 蓄电池

| 类（省略 `EPSLibrary.` 前缀） | 说明 | 端口 | 主要参数 | 输出 |
|---|---|---|---|---|
| `Battery.Components.CapacitorWithSOC` | Capacitor changi | RealInput u1, NegativePin n1, PositivePin p1 | `KCSOC`=1, `Tref`=293.15 | — |
| `Battery.Components.CycleNr` | Cycles | RealInput u1, RealOutput y | `CycleNini`=1 | — |
| `Battery.Components.SOC` | Charge state cal | RealInput u, RealOutput SOC | `Np`=1, `Min`=0 | — |
| `Battery.Components.SupplyPort` | 供电端口 | PositivePin p, NegativePin n | — | — |
| `Battery.Components.VariableCapacitor` | Ideal linear ele | RealInput C | `T_ref`=293.15, `alpha`=5e-5, `Cmin`=Modelica.Constants… | — |
| `Battery.Components.VoltageTranslator` | SOC-V转换模型 | RealInput SOC, RealOutput V | `table`={{0, 3.3}, {0.05, … | — |

## 母线调节与变换

| 类（省略 `EPSLibrary.` 前缀） | 说明 | 端口 | 主要参数 | 输出 |
|---|---|---|---|---|
| `BEA.BEA` | — | RealOutput Vbea, RealInput V_Battery | `Kp`=-20, `Ki`=3, `V_Target`=29.8 | — |
| `BEA.BEA_PI` | 蓄电池误差放大器 | RealOutput Vbea, RealInput V_Battery | `Kp`=-20, `Ki`=3, `V_Target`=29.8 | — |
| `BusbarFilters.BusbarFilters` | 母线滤波器   | PositivePin in_p, NegativePin in_n, PositivePin out_p, NegativePin out_n | `C`=20, `v_start`=29 | — |
| `BusbarFilters.Components.TwoPort` | 电学双端口 | PositivePin in_p, NegativePin in_n, PositivePin out_p, NegativePin out_n | — | — |
| `ChargeRegulator.BCR` | 充电调节器 | RealInput Vmea, RealInput Vbatt, PositivePin in_p, NegativePin in_n, PositivePin out_p, NegativePin out_n | `ChargeCurrentStd`=15, `ChargeVoltageStd`=87, `Eta_Charge`=1, `Vm_min`=4.33, `Vm_max`=9, `LossPower`=0 | — |
| `ChargeShuntRegulator.ChargeShuntRegulator` | 充电分流调节器模型 | PositivePin in_p, NegativePin in_n, PositivePin out_p, NegativePin out_n, RealInput Vbea, PositivePin out_supply_p, RealInput Vmea | `N`=15, `ShuntStartPoint`={7, 7.1, 7.2, 7.3,…, `ShuntEndPoint`={6.8, 6.9, 7, 7.1,…, `ChargeStartPoint`={7, 7.1, 7.2, 7.3,…, `ChargeEndPoint`={6.8, 6.9, 7, 7.1,…, `ShuntGap`=ShuntStartPoint - … | — |
| `ChargeShuntRegulator.Components.ChargeShuntRegulatorSingle` | 单路充电分流调节器模型 | RealOutput Data, RealInput Vbea, PositivePin out_supply_p, PositivePin in_p, NegativePin in_n, PositivePin out_p, NegativePin out_n, RealInput Vmea | `ShuntStartPoint`=7, `ShuntEndPoint`=6.8, `ShuntGap`=0.2, `ChargeStartPoint`=7, `ChargeEndPoint`=6.8, `ChargeGap`=0.1 | — |
| `ChargeShuntRegulator.Components.Controller` | — | RealInput Vctrl, RealOutput y | `ShuntStartPoint`=7, `ShuntEndPoint`=6.8, `ShuntGap`=0.1 | — |
| `ChargeShuntRegulator.Components.Controller_BEA` | — | RealInput Vctrl, RealOutput y, BooleanOutput G_BEA | `ChargeStartPoint`=7, `ChargeEndPoint`=6.8, `ChargeGap`=0.1 | — |
| `ChargeShuntRegulator.Components.Controller_Charge` | — | RealInput Vctrl, RealOutput y | `ChargeStartPoint`=7, `ChargeEndPoint`=6.8, `ChargeGap`=0.1 | — |
| `ChargeShuntRegulator.Components.Controller_MEA` | — | RealInput Vctrl, RealOutput y, BooleanOutput G_MEA | `ShuntStartPoint`=7, `ShuntEndPoint`=6.8, `ShuntGap`=0.1 | — |
| `ChargeShuntRegulator.Components.Converge` | 汇流模型 | PositivePin in_p, NegativePin in_n, PositivePin out_p, NegativePin out_n | `N`=5 | — |
| `DischargeRegulator.Components.BDR_Controller` | — | RealInput Vmea, RealOutput y, BooleanOutput BDR_Control | `threshold`=3.67, `Vout_datum`=103 | — |
| `DischargeRegulator.Components.Boost` | 升压电路模型 | BooleanInput control, RealInput Vout, PositivePin in_p, NegativePin in_n, PositivePin out_p, NegativePin out_n | `Eta_Discharge`=1 | — |
| `DischargeRegulator.Components.IdealBoost` | — | BooleanInput control, RealInput Vout, PositivePin in_p, NegativePin in_n, PositivePin out_p, NegativePin out_n | `V_rated`=66, `LossPower`=0 | — |
| `DischargeRegulator.Components.IdealDiode` | 理想二极管 | — | `Ron`=1e-5, `Goff`=1e-5, `Vknee` | — |
| `DischargeRegulator.Components.TwoPort` | 电学双端口 | PositivePin in_p, NegativePin in_n, PositivePin out_p, NegativePin out_n | — | — |
| `DischargeRegulator.DischargeRegulator` | 放电调节器 | RealInput Vmea, PositivePin in_p, NegativePin in_n, PositivePin out_p, NegativePin out_n | `threshold`=3.67, `Vout_datum`=103, `Eta_Discharge`=1 | `PowerOut` |
| `MEA.MEA` | 主误差放大器 | RealOutput Vmea, PositivePin in_p, NegativePin in_n | — | — |
| `MEA.MEA_PI` | MEA的PI控制模型 | RealOutput Vmea, RealInput Vb | `Kp`=20, `Ki`=3, `V_Target`=29.8 | — |
| `MEA.MEA_S3R` | S3R主误差放大器 | RealOutput Vbcr, RealOutput Vbdr, RealOutput Vshunt, PositivePin p, NegativePin n | `N`=8, `V_Target`=29.85, `Kp`=-0.5, `Ki`=10, `yMax`=15, `yMin`=0 | — |
| `ShuntRegulator.Components.Controller` | — | RealInput Vctrl, RealOutput y | `ShuntStartPoint`=7, `ShuntEndPoint`=6.8, `ShuntGap`=0.1 | — |
| `ShuntRegulator.Components.Converge` | 汇流模型 | PositivePin in_p, NegativePin in_n, PositivePin out_p, NegativePin out_n | `N`=5 | — |
| `ShuntRegulator.Components.ShuntRegulator_Single` | 单路分流调节器模型 | RealOutput Data, RealInput Vs3r, PositivePin in_p, NegativePin in_n, PositivePin out_p, NegativePin out_n | `ShuntStartPoint`=7, `ShuntEndPoint`=6.8, `ShuntGap`=0.1 | — |
| `ShuntRegulator.Components.TwoPort` | 电学双端口 | PositivePin in_p, NegativePin in_n, PositivePin out_p, NegativePin out_n | — | — |
| `ShuntRegulator.ShuntRegulator` | 分流调节器模型 | PositivePin in_p, NegativePin in_n, PositivePin out_p, NegativePin out_n, RealInput Vbea | `N`=15, `ShuntStartPoint`={7, 7.1, 7.2, 7.3,…, `ShuntEndPoint`={6.8, 6.9, 7, 7.1,…, `ShuntGap`=ShuntStartPoint - … | — |

## 环境与公用

| 类（省略 `EPSLibrary.` 前缀） | 说明 | 端口 | 主要参数 | 输出 |
|---|---|---|---|---|
| `Environment.Environment` | 环境模型 | RealInput SolarAngleInput, RealInput ShieldRateInput, RealInput SolarInput, RealOutput SolarAngle, RealOutput ShieldRate, RealOutput Solar | `SolarInputType`=1, `SolarIrradiance`=1353, `SolarTime`=54 * 60, `Period`=91 * 60, `ChangeTime`=8, `StartDarkTime`=37 * 60 | — |
| `Utilities.Converge` | 汇流模型 | PositivePin in_p, NegativePin in_n, PositivePin out_p, NegativePin out_n | `N`=5 | — |
| `Utilities.Line` | 有功率损耗的连接线 | PositivePin pin_p, NegativePin pin_n | `L`=1, `K`=0.0001 | — |
| `Utilities.MPPTController` | 扰动观察法，爬坡速度慢 | PositivePin in_p, NegativePin in_n, PositivePin out_p, NegativePin out_n | — | — |
| `Utilities.MPPTController2` | 电导增量法 | PositivePin in_p, NegativePin in_n, PositivePin out_p, NegativePin out_n | — | — |
| `Utilities.RelativeGround` | 相对地模型 | Pin p | `V_Ground`=0 | — |

## EPS_Frame（整星电源系统框架层，粒度更粗）

整星级建模用这一层；它自带太阳阵、蓄电池、控制器、负载的成套模型。可用类：

- `EPS_Frame.Battery.BasicBattery.BasicBattery_Static`　蓄电池基类静态模型
- `EPS_Frame.Battery.BasicBattery.BasicBattery_dynamic`　蓄电池基类动态模型
- `EPS_Frame.Battery.BatteryReverseCal`　蓄电池推导计算模型
- `EPS_Frame.Battery.Battery_Li`　动态锂离子蓄电池
- `EPS_Frame.Controller.AdjController_SCDR`　全调节充综合电源控制器
- `EPS_Frame.Controller.BasicController.BasicController`　控制器基类
- `EPS_Frame.Controller.BasicController.BasicController_Adj`　全调节综合电源控制器基类
- `EPS_Frame.Controller.BasicController.BasicController_AdjAndNotAdj`　全调不调混合综合电源控制器
- `EPS_Frame.Controller.BasicController.BasicController_NotAdj`　不调节综合电源控制器基类
- `EPS_Frame.Controller.BasicController.Controller_AdjAndNotAdj2`　全调不调混合综合电源控制器
- `EPS_Frame.Controller.BasicController.Controller_Charge`　充电控制器模型
- `EPS_Frame.Controller.BasicController.Controller_Supply`　供电控制器模型
- `EPS_Frame.Controller.Controller_AdjAndNotAdj`　全调不调混合综合电源控制器
- `EPS_Frame.Controller.Controller_Dynamic`
- `EPS_Frame.Controller.Controller_Dynamic_XTT`　XTT功率级控制器模型
- `EPS_Frame.Controller.Controller_NotAdj`　不调节综合电源控制器
- `EPS_Frame.Controller.PowerControllerReverseCal`　全调节、不调节母线控制器推导计算模型
- `EPS_Frame.Controller.PowerControllerReverseCalArea`　全调节、不调节母线推导计算太阳阵面积控制器模型
- `EPS_Frame.Environment.Components.IrradiationCal`　光强计算模块
- `EPS_Frame.Environment.Environment`　环境模型
- `EPS_Frame.Environment.Environment_2`　环境模型_2
- `EPS_Frame.Environment.Environment_3`　环境模型
- `EPS_Frame.Environment.Environment_Interval`　阳照阴影间隔输入模型，各翼相同
- `EPS_Frame.Environment.Environment_Rev`　环境模型
- `EPS_Frame.Load.BaseLoad`　一般负载模型
- `EPS_Frame.Load.BasicLoad.BasicLoad`　周期负载基类模型
- `EPS_Frame.Load.Components.PeriodicModePower`　周期性负载
- `EPS_Frame.Load.Components.PermanentCurrent`　恒电流负载
- `EPS_Frame.Load.Components.PermanentPower`　恒功率负载
- `EPS_Frame.Load.Components.TaskModePower`　任务型负载模型
- `EPS_Frame.Load.Load_Period`　周期负载模型
- `EPS_Frame.Load.Loads`　负载模型
- `EPS_Frame.Load.LoadsReverseAreaCal`　负载模型
- `EPS_Frame.Load.PPULoad`　电推负载模型
- `EPS_Frame.RevCalculate.BatteryConfig_DS_RevCal`　双太阳电池阵蓄电池组配置推导计算
- `EPS_Frame.RevCalculate.BatteryConfig_SS_RevCal`　双太阳电池阵蓄电池组配置推导计算
- `EPS_Frame.SolarArray.BasicSolarArray.BasicSolarArray`　太阳翼基类模型
- `EPS_Frame.SolarArray.Components.CurveFitting_I`　入射角-电流,指数曲线拟合公式y=a*e^(b*x)+c
- `EPS_Frame.SolarArray.Components.CurveFitting_V`　入射角-电压,指数曲线拟合公式y=a*e^(b*x)+c
- `EPS_Frame.SolarArray.Components.IncidentCal`　入射角计算模块
- `EPS_Frame.SolarArray.Components.IrradiationLossCoefficientCal`　辐照损失系数计算
- `EPS_Frame.SolarArray.Components.KiCal`　总电流损失系数计算模块
- `EPS_Frame.SolarArray.Components.KvCal`　总电压损失系数计算模块
- `EPS_Frame.SolarArray.Components.SeriesAndParallelNumbersCal`　串并联数计算
- `EPS_Frame.SolarArray.Components.SeriesAndParallelNumbersReverseCal`　串并联数推导计算
- `EPS_Frame.SolarArray.Components.SunIncidentIFCal`　太阳入射角影响因子计算
- `EPS_Frame.SolarArray.Components.UVLossCoefficientCal`　紫外损失系数计算
- `EPS_Frame.SolarArray.SolarArray`　太阳能电池阵模型
- `EPS_Frame.SolarArray.SolarArrayReverseCal`　太阳能电池阵推导计算模型
- `EPS_Frame.SolarArray.SolarArray_GaAs`　三结砷化镓太阳翼
- `EPS_Frame.SolarArray.SolarArray_Table`　太阳电池阵模型——表格计算
- `EPS_Frame.SolarArray.SolarArray_mp`　太阳电池阵模型——工作点计算
- `EPS_Frame.System.PowerSystem_Adj`　全调节电源系统模型
- `EPS_Frame.System.PowerSystem_AdjAndNotAdj`　全调不调混合电源系统模型
- `EPS_Frame.System.PowerSystem_AdjAndNotAdj2`　全调不调混合电源系统模型
- `EPS_Frame.System.PowerSystem_NotAdj`　不调节电源系统模型
- `EPS_Frame.Utilities.CombiTimeTable_Integer`
- `EPS_Frame.Utilities.MissionDateTrans`　日时分秒转换为秒
- `EPS_Frame.Utilities.TimeTable_Integer`

## 不可用的类（MSL 4.0 下检查失败，不要用）

| 类 | 原因 |
|---|---|
| `Battery.BatteryGroup` | 库内残留引用（`BasicLibrary` / `Mars_Power` / `PowerBalance` / `EPS.SupplySystem` 等外部包未随库发布） |
| `Battery.Components.VoltageTranslator2` | 库内残留引用（`BasicLibrary` / `Mars_Power` / `PowerBalance` / `EPS.SupplySystem` 等外部包未随库发布） |
| `Battery.Li_Battery` | 库内残留引用（`BasicLibrary` / `Mars_Power` / `PowerBalance` / `EPS.SupplySystem` 等外部包未随库发布） |
| `EPS_Frame.Battery.Battery` | 库内残留引用（`BasicLibrary` / `Mars_Power` / `PowerBalance` / `EPS.SupplySystem` 等外部包未随库发布） |
| `EPS_Frame.Battery.Battery_Dynamic` | 库内残留引用（`BasicLibrary` / `Mars_Power` / `PowerBalance` / `EPS.SupplySystem` 等外部包未随库发布） |
| `EPS_Frame.Battery.Components.TemperChargingEffiencyFactorCal` | 库内残留引用（`BasicLibrary` / `Mars_Power` / `PowerBalance` / `EPS.SupplySystem` 等外部包未随库发布） |
| `EPS_Frame.Battery.Components.TemperDischargingEffiencyFactorCal` | 库内残留引用（`BasicLibrary` / `Mars_Power` / `PowerBalance` / `EPS.SupplySystem` 等外部包未随库发布） |
| `EPS_Frame.RevCalculate.SolarArea_DS_RevCal` | 库内残留引用（`BasicLibrary` / `Mars_Power` / `PowerBalance` / `EPS.SupplySystem` 等外部包未随库发布） |
| `EPS_Frame.RevCalculate.SolarArea_SS_RevCal` | 库内残留引用（`BasicLibrary` / `Mars_Power` / `PowerBalance` / `EPS.SupplySystem` 等外部包未随库发布） |
| `EPS_Frame.System.Example2` | 库内残留引用（`BasicLibrary` / `Mars_Power` / `PowerBalance` / `EPS.SupplySystem` 等外部包未随库发布） |
| `MEA.MEA_S4R` | 库内残留引用（`BasicLibrary` / `Mars_Power` / `PowerBalance` / `EPS.SupplySystem` 等外部包未随库发布） |
| `SolarArray.Components.SolarCell` | 库内残留引用（`BasicLibrary` / `Mars_Power` / `PowerBalance` / `EPS.SupplySystem` 等外部包未随库发布） |
| `System.System_S3R` | 库内残留引用（`BasicLibrary` / `Mars_Power` / `PowerBalance` / `EPS.SupplySystem` 等外部包未随库发布） |
| `System.System_S4R` | 库内残留引用（`BasicLibrary` / `Mars_Power` / `PowerBalance` / `EPS.SupplySystem` 等外部包未随库发布） |
| `System.model1` | 库内残留引用（`BasicLibrary` / `Mars_Power` / `PowerBalance` / `EPS.SupplySystem` 等外部包未随库发布） |
| `Utilities.CDCapacity_Cal` | 库内残留引用（`BasicLibrary` / `Mars_Power` / `PowerBalance` / `EPS.SupplySystem` 等外部包未随库发布） |

其中蓄电池组 `Battery.Li_Battery`、`Battery.BatteryGroup`、`Battery.Components.VoltageTranslator2` 
失败的原因是 `Modelica.Blocks.Tables.CombiTable2D` 在 MSL 4.0 中已更名为 `CombiTable2Ds`。
需要蓄电池组时，用 `Battery.Components.SOC` + `Battery.Components.VoltageTranslator`
（一维查表，检查通过）自行组装，见 `templates/eps-examples.md` 的例 5。
