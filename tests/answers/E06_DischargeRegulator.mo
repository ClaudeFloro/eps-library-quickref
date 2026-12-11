package E06_DischargeRegulator
  model Test "放电调节器在母线误差信号下降时投入"
    Modelica.Electrical.Analog.Sources.ConstantVoltage battery(V = 30) "蓄电池组";
    EPSLibrary.DischargeRegulator.DischargeRegulator bdr(
      threshold = 3.67, Vout_datum = 103, Eta_Discharge = 0.95);
    Modelica.Blocks.Sources.Ramp vmea(height = -4, offset = 6, duration = 8, startTime = 1) "母线误差放大器信号";
    Modelica.Electrical.Analog.Basic.Resistor busLoad(R = 60);
    Modelica.Electrical.Analog.Basic.Ground ground;
  equation
    connect(vmea.y, bdr.Vmea);
    connect(battery.p, bdr.in_p);
    connect(bdr.in_n, battery.n);
    connect(battery.n, ground.p);
    connect(bdr.out_p, busLoad.p);
    connect(busLoad.n, bdr.out_n);
    connect(bdr.out_n, ground.p);
    annotation(experiment(StartTime = 0, StopTime = 12, Interval = 0.01, Tolerance = 1e-6));
  end Test;
end E06_DischargeRegulator;
