# 可直接改的 EPSLibrary 例子

下面每个例子都在 Sysplorer 2026b + MSL 4.0.0.TY.1 下检查并仿真通过。
照着改参数和拓扑即可，**不要改端口名**。

## 例 1　综合负载（RLC 并联）挂 42 V 母线

```modelica
package Demo1
  model Test "感性负载按时序表投切"
    import SI = Modelica.Units.SI;
    Modelica.Electrical.Analog.Sources.ConstantVoltage bus(V = 42) "母线电压源";
    Modelica.Electrical.Analog.Basic.Ground ground;
    EPSLibrary.ComprehensiveLoads.Load_RLC_P_Base load(
      Table_Main = {{0.0, 0, 0}, {3.0, 1, 80}},
      R1_r = 800, L1_l = 0.004, C1_c = 0.004,
      LineLoss = 0.02, Vin_Lowest = 18) "RLC 并联综合负载";
  equation
    connect(bus.p, load.in_p);
    connect(load.in_n, bus.n);
    connect(bus.n, ground.p);
    annotation(experiment(StartTime = 0, StopTime = 20, Interval = 0.02, Tolerance = 1e-6));
  end Test;
end Demo1;
```

要点：负载族端口是 `in_p` / `in_n`，没有输出端；负载是用"时序表 + 可变电阻"实现的，
`Table_Main` 第三列是功耗（W），不是电阻值。

## 例 2　线缆压降

`Utilities.Line` 的端口叫 `pin_p` / `pin_n`，电阻是 `K * L`：

```modelica
    EPSLibrary.Utilities.Line line(L = 30, K = 0.001) "有损线缆，R = K*L = 0.03 Ω";
  equation
    connect(bus.p, line.pin_p);
    connect(line.pin_n, load.in_p);
```

## 例 3　太阳电池片：面积和热端口都必须给

```modelica
package Demo3
  model Test "单片 4*6 电池在恒定光照下的输出"
    Modelica.Blocks.Sources.Constant g(k = 1353) "光照强度";
    EPSLibrary.SolarArray.Components.SolarCell_Std cell(
      Ns = 16, Np = 4,
      SolarCellArea = 24) "4*6 cm 电池片，16 串 4 并";
    Modelica.Thermal.HeatTransfer.Sources.FixedTemperature cellTemp(T = 293.15);
    Modelica.Electrical.Analog.Basic.Resistor rload(R = 12);
    Modelica.Electrical.Analog.Basic.Ground ground;
  equation
    connect(g.y, cell.G);
    connect(cellTemp.port, cell.heatPort);
    connect(cell.p, rload.p);
    connect(rload.n, cell.n);
    connect(cell.n, ground.p);
    annotation(experiment(StartTime = 0, StopTime = 2, Interval = 0.002, Tolerance = 1e-6));
  end Test;
end Demo3;
```

要点：端口是 `p` / `n`（继承自 `SupplyPort`）；`SolarCellArea` 默认 `1e-4`，不设就没有输出；
`heatPort` 悬空同样没有输出。两条见 `references/eps-pitfalls.md` 的 P1、P2。

## 例 4　数组端口的调节器

`ShuntRegulator` / `ChargeShuntRegulator` 的输入端是 `N` 路数组，要逐路接：

```modelica
    parameter Integer N = 4;
    Modelica.Electrical.Analog.Sources.ConstantVoltage sa[N](each V = 115);
    Modelica.Electrical.Analog.Basic.Resistor rsa[N](each R = 3);
    EPSLibrary.ShuntRegulator.ShuntRegulator shunt(
      N = N,
      ShuntStartPoint = {7.0, 7.1, 7.2, 7.3},
      ShuntEndPoint   = {6.8, 6.9, 7.0, 7.1});
  equation
    for i in 1:N loop
      connect(sa[i].p, rsa[i].p);
      connect(rsa[i].n, shunt.in_p[i]);
      connect(shunt.in_n[i], sa[i].n);
    end for;
```

`N`、`ShuntStartPoint`、`ShuntEndPoint` 三者长度必须一致。输出端 `out_p` / `out_n` 是标量。

## 例 5　用 SOC + 查表自己拼蓄电池组

`Battery.Li_Battery` 和 `Battery.BatteryGroup` 在 MSL 4.0 下不可用（见 P5）。替代做法：

```modelica
package Demo5
  model Test "蓄电池组恒流放电"
    parameter Integer Ns = 20 "单体串联数";
    EPSLibrary.Battery.Components.SOC soc(Np = 1, Q0 = 40, SOCini = 0.8) "荷电状态";
    EPSLibrary.Battery.Components.VoltageTranslator translator(Ns = Ns) "SOC → 组端电压";
    Modelica.Blocks.Math.Gain discharge(k = -1) "放电电流对 SOC 为负";
    Modelica.Electrical.Analog.Sensors.CurrentSensor currentSensor;
    Modelica.Electrical.Analog.Sources.SignalVoltage pack "电池组等效电压源";
    Modelica.Electrical.Analog.Basic.Resistor rload(R = 15);
    Modelica.Electrical.Analog.Basic.Ground ground;
  equation
    connect(currentSensor.i, discharge.u);
    connect(discharge.y, soc.u);
    connect(soc.SOC, translator.SOC);
    connect(translator.V, pack.v);
    connect(pack.p, currentSensor.p);
    connect(currentSensor.n, rload.p);
    connect(rload.n, pack.n);
    connect(pack.n, ground.p);
    annotation(experiment(StartTime = 0, StopTime = 7200, Interval = 2, Tolerance = 1e-6));
  end Test;
end Demo5;
```

要点：`soc` 的 `Np` 保持 1（P3）；电流要取负号才会放电；`translator` 的 `Ns` 是单体串联数，
输出是整组电压。
