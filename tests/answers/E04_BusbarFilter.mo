package E04_BusbarFilter
  model Test "母线滤波器抑制纹波"
    Modelica.Blocks.Sources.Sine ripple(amplitude = 2, f = 50, offset = 42);
    Modelica.Electrical.Analog.Sources.SignalVoltage src;
    Modelica.Electrical.Analog.Basic.Ground ground;
    Modelica.Electrical.Analog.Basic.Resistor rs(R = 0.05);
    EPSLibrary.BusbarFilters.BusbarFilters filter(C = 20, v_start = 42);
    Modelica.Electrical.Analog.Basic.Resistor rload(R = 10);
  equation
    connect(ripple.y, src.v);
    connect(src.n, ground.p);
    connect(src.p, rs.p);
    connect(rs.n, filter.in_p);
    connect(filter.in_n, src.n);
    connect(filter.out_p, rload.p);
    connect(rload.n, filter.out_n);
    annotation(experiment(StartTime = 0, StopTime = 0.5, Interval = 0.0002, Tolerance = 1e-6));
  end Test;
end E04_BusbarFilter;
