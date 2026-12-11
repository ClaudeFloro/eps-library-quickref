package E08_SolarCell
  model Test "太阳电池串在光照阶跃下的输出"
    Modelica.Blocks.Sources.Step g(height = 1380, startTime = 1, offset = 0) "光照强度";
    EPSLibrary.SolarArray.Components.SolarCell_Std cell(Ns = 22, Np = 9, SolarCellArea = 24);
    Modelica.Electrical.Analog.Basic.Resistor rload(R = 20);
    Modelica.Electrical.Analog.Basic.Ground ground;
    Modelica.Thermal.HeatTransfer.Sources.FixedTemperature cellTemp(T = 298.15) "电池片温度";
  equation
    connect(g.y, cell.G);
    connect(cell.p, rload.p);
    connect(rload.n, cell.n);
    connect(cell.n, ground.p);
    connect(cellTemp.port, cell.heatPort);
    annotation(experiment(StartTime = 0, StopTime = 5, Interval = 0.005, Tolerance = 1e-6));
  end Test;
end E08_SolarCell;
