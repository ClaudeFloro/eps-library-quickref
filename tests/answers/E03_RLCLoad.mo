package E03_RLCLoad
  model Test "RLC 串联综合负载"
    Modelica.Electrical.Analog.Sources.ConstantVoltage bus(V = 42);
    Modelica.Electrical.Analog.Basic.Ground ground;
    EPSLibrary.ComprehensiveLoads.Load_RLC_S_Base load(
      Table_Main = {{0.0, 0, 0}, {2.0, 1, 60}, {20.0, 1, 120}},
      R1_r = 500, L1_l = 0.002, C1_c = 0.002, Vin_Lowest = 18);
  equation
    connect(bus.p, load.in_p);
    connect(load.in_n, bus.n);
    connect(bus.n, ground.p);
    annotation(experiment(StartTime = 0, StopTime = 40, Interval = 0.04, Tolerance = 1e-6));
  end Test;
end E03_RLCLoad;
