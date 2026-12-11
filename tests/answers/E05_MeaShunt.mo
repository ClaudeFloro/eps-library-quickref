package E05_MeaShunt
  model Test "S3R 母线调节：MEA 采样母线电压，驱动 3 路分流调节器"
    parameter Integer N = 3 "分流调节器路数";
    Modelica.Electrical.Analog.Sources.ConstantVoltage sa[N](each V = 120) "太阳阵分阵等效源";
    Modelica.Electrical.Analog.Basic.Resistor rsa[N](each R = 2) "分阵内阻";
    Modelica.Electrical.Analog.Basic.Ground ground;
    EPSLibrary.ShuntRegulator.ShuntRegulator shunt(
      N = N,
      ShuntStartPoint = {7.0, 7.2, 7.4},
      ShuntEndPoint = {6.8, 7.0, 7.2});
    EPSLibrary.MEA.MEA mea;
    Modelica.Electrical.Analog.Basic.Resistor rload(R = 50) "母线负载";
  equation
    for i in 1:N loop
      connect(sa[i].p, rsa[i].p);
      connect(rsa[i].n, shunt.in_p[i]);
      connect(shunt.in_n[i], sa[i].n);
      connect(sa[i].n, ground.p);
    end for;
    connect(shunt.out_p, rload.p);
    connect(rload.n, shunt.out_n);
    connect(shunt.out_n, ground.p);
    connect(shunt.out_p, mea.in_p);
    connect(mea.in_n, ground.p);
    connect(mea.Vmea, shunt.Vbea);
    annotation(experiment(StartTime = 0, StopTime = 2, Interval = 0.002, Tolerance = 1e-6));
  end Test;
end E05_MeaShunt;
