package E09_SolarWing
  model Test "太阳电池阵翼在梯形光照下向 167 V 母线供电"
    parameter Integer N = 5 "分阵数";
    EPSLibrary.SolarArray.SolarArrayWing wing(
      N = N,
      Ns = {22, 22, 21, 21, 21},
      Np_SubArray_4_6 = {9, 5, 9, 5, 4},
      Np_SubArray_3_4 = {0, 7, 0, 7, 6});
    EPSLibrary.SolarArray.Components.Converge converge(N = N);
    Modelica.Blocks.Sources.Trapezoid irradiance(amplitude = 1380, width = 60, period = 95, startTime = 35) "光照强度";
    Modelica.Blocks.Sources.Constant shield[N](each k = 0) "遮挡率";
    Modelica.Blocks.Sources.Constant solarAngle(k = 15) "太阳入射角";
    Modelica.Thermal.HeatTransfer.Sources.FixedTemperature wingTemp(T = 298.15);
    Modelica.Blocks.Sources.Constant busLevel(k = 167) "母线电压";
    Modelica.Electrical.Analog.Sources.SignalVoltage busLoad;
    Modelica.Electrical.Analog.Basic.Ground ground;
  equation
    connect(irradiance.y, wing.G);
    connect(shield.y, wing.ShieldTable);
    connect(solarAngle.y, wing.SolarAngle);
    connect(wingTemp.port, wing.heatPort);
    connect(wing.out_p, converge.in_p);
    connect(wing.out_n, converge.in_n);
    connect(busLevel.y, busLoad.v);
    connect(converge.out_p, busLoad.p);
    connect(busLoad.n, converge.out_n);
    connect(busLoad.n, ground.p);
    annotation(experiment(StartTime = 0, StopTime = 190, Interval = 0.1, Tolerance = 1e-6));
  end Test;
end E09_SolarWing;
