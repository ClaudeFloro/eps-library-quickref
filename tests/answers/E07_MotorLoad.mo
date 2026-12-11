package E07_MotorLoad
  model Test "直流电机负载带阶跃负载转矩"
    Modelica.Electrical.Analog.Sources.ConstantVoltage bus(V = 42);
    Modelica.Electrical.Analog.Basic.Ground ground;
    EPSLibrary.MotorLoads.Load_DCMotor_Base motor(TLoad = 40, tStep = 2, JLoad = 0.2);
  equation
    connect(bus.p, motor.in_p);
    connect(motor.in_n, bus.n);
    connect(bus.n, ground.p);
    annotation(experiment(StartTime = 0, StopTime = 10, Interval = 0.01, Tolerance = 1e-6));
  end Test;
end E07_MotorLoad;
