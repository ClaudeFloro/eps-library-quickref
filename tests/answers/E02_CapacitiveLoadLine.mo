package E02_CapacitiveLoadLine
  model Test "容性负载经有损线路接到母线"
    Modelica.Electrical.Analog.Sources.ConstantVoltage bus(V = 29.5);
    Modelica.Electrical.Analog.Basic.Ground ground;
    EPSLibrary.Utilities.Line line(L = 20, K = 0.002);
    EPSLibrary.CapacitiveLoads.Load_Capacitor_Base load(
      Table_Main = {{0.0, 0, 0}, {5.0, 1, 40}, {30.0, 0, 0}},
      C1_c = 0.01, R1_r = 0.01, R2_r = 0.01, Vin_Lowest = 18);
  equation
    connect(bus.p, line.pin_p);
    connect(line.pin_n, load.in_p);
    connect(load.in_n, bus.n);
    connect(bus.n, ground.p);
    annotation(experiment(StartTime = 0, StopTime = 50, Interval = 0.05, Tolerance = 1e-6));
  end Test;
end E02_CapacitiveLoadLine;
