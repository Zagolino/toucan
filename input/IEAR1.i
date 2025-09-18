
#Canal de água
T_in = 311.15 #K
V_in = 1.92 #m/s
pressure = 1.7e5 #Pa

#Nucleo
Core_pot = 3.5e6



[GlobalParams]
  rdg_slope_reconstruction = full
  initial_p = ${pressure}
  initial_vel = ${V_in}
  initial_T = ${T_in}

  fp = fp
[]

[Functions]
  [velocity_coast_down]
    type = PiecewiseLinear
    x = '0    3    46   100'   # Tempo [s]
    y = '1.92  1.7856  0.5184  0.0'   # Velocidade [m/s]
  []
[]

[FluidProperties]
  [fp]
    type = SimpleFluidProperties
    density0 = 992.8  # kg/m³ @ 38°C
    thermal_expansion = 0.000207  # 1/K @ 40°C
    viscosity = 0.000653  # Pa·s @ 40°C
    cp = 4178  # J/kg·K @ 40°C
    thermal_conductivity = 0.631  # W/m·K @ 40°C
  []
[]

[SolidProperties]
  [clad]
    type = ThermalFunctionSolidProperties
    rho = 2700     
    k = 170
    cp = 900
  []

  [core]    #U3Si2 - Al
    type = ThermalFunctionSolidProperties
    rho = 3000        #tudo chutado a principio
    k = 25
    cp = 600
  []

[]

[Materials]

  #Esses materiais devem ser calculados dinamicamente futuramente!
  [friction_material]
    type = ADGenericFunctionMaterial
    prop_names = 'f_D'
    prop_values = '0.02'
    block = 'channel'
  []
  [heat_transfer_material]
    type = ADGenericFunctionMaterial
    prop_names = 'Hw'
    prop_values = '11000'
    block = 'channel'
  []
[]

[ControlLogic]
  [inlet_control]
    type = TimeFunctionComponentControl
    component = inlet
    parameter = vel
    function = velocity_coast_down
  []
[]

[Closures]
  [thm_closure]
    type = Closures1PhaseTHM
  []
[]

[Components]
  [channel]
    type = FlowChannel1Phase
    position = '0 0 0'
    orientation = '0 0 1'
    length = 0.6
    n_elems = 40
    A = 1.81e-4
    D_h = 0.00553
    
  []

  [inlet]
    type = InletVelocityTemperature1Phase
    input = 'channel:in'
    T = ${T_in}
    vel = ${V_in}
  []

  [outlet]
    type = Outlet1Phase
    input = 'channel:out'

    p = ${pressure}
  []

  [heat_clad]
    type = HeatStructurePlate
    position = '0 0 0'
    orientation = '0 0 1'
    depth = 62.6e-3
    length = 0.6
    n_elems = 40
    names = 'combustivel revestimento'
    widths = '0.00076 0.00038'
    n_part_elems = '5 3'
    solid_properties = 'core clad'
    solid_properties_T_ref = '317.45 317.45'

    initial_T = ${T_in}
  []

  [potencia]
    type = TotalPower
    power = ${Core_pot}
  []

  [core_heat]
    type = HeatSourceFromTotalPower
    hs = heat_clad
    power = potencia
    regions = 'combustivel'
    power_fraction = 0.0417
  []

  [transcal]
    type = HeatTransferFromHeatStructure1Phase
    flow_channel = channel
    hs = heat_clad
    hs_side = OUTER
    P_hf = 62.6e-3
   
  []

[]

[Preconditioning]
  [SMP]
    type = SMP
    full = true
  []
[]

[Executioner]
  type = Transient
  start_time = 0
  end_time = 10
  [TimeStepper]
    type = IterationAdaptiveDT
    dt = 0.1
    optimal_iterations = 10
    iteration_window = 2
  []
  
  solve_type = NEWTON
  nl_rel_tol = 1e-6
  nl_abs_tol = 1e-9
  nl_max_its = 50
  l_tol = 1e-3
  l_max_its = 10
  petsc_options_iname = '-pc_type'
  petsc_options_value = 'lu'
[]

[Outputs]
  exodus = true
  print_linear_residuals = true
[]

