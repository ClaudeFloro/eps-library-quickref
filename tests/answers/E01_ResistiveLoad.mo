package E01_ResistiveLoad
  model Test "阻性负载按时序表开关机"
    Modelica.Electrical.Analog.Sources.ConstantVoltage bus(V = 29.5) "母线电压源";
    Modelica.Electrical.Analog.Basic.Ground ground;
    EPSLibrary.ResistiveLoads.Load_Resistor_Base load(
      Table_Main = {{0.0, 0, 0}, {10.0, 1, 30}, {40.0, 0, 0}, {60.0, 1, 50}},
      LineLoss = 0.05,
      Vin_Lowest = 18);
  equation
    connect(bus.p, load.in_p);
    connect(load.in_n, bus.n);
    connect(bus.n, ground.p);
    annotation(experiment(StartTime = 0, StopTime = 100, Interval = 0.1, Tolerance = 1e-6));
  end Test;
end E01_ResistiveLoad;
