package E10_BatterySOC
  model Test "蓄电池组放电：电流积分得到 SOC，再由 SOC 查得组端电压"
    parameter Integer Ns = 24 "单体串联数";
    EPSLibrary.Battery.Components.SOC soc(Np = 1, Q0 = 30, SOCini = 0.9);
    EPSLibrary.Battery.Components.VoltageTranslator translator(Ns = Ns);
    Modelica.Blocks.Math.Gain discharge(k = -1) "放电电流对 SOC 为负";
    Modelica.Electrical.Analog.Sources.SignalVoltage pack "蓄电池组等效电压源";
    Modelica.Electrical.Analog.Basic.Resistor packR(R = 0.08) "组内阻";
    Modelica.Electrical.Analog.Basic.Ground ground;
    Modelica.Electrical.Analog.Sensors.CurrentSensor currentSensor;
    EPSLibrary.ResistiveLoads.Load_Resistor_Base load(
      Table_Main = {{0.0, 1, 300}, {1800.0, 1, 600}}, Vin_Lowest = 60);
  equation
    connect(currentSensor.i, discharge.u);
    connect(discharge.y, soc.u);
    connect(soc.SOC, translator.SOC);
    connect(translator.V, pack.v);
    connect(pack.p, packR.p);
    connect(packR.n, currentSensor.p);
    connect(currentSensor.n, load.in_p);
    connect(load.in_n, pack.n);
    connect(pack.n, ground.p);
    annotation(experiment(StartTime = 0, StopTime = 3600, Interval = 1, Tolerance = 1e-6));
  end Test;
end E10_BatterySOC;
