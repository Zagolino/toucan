
#Canal de água

T_in = 311.15 #K
V_in = 1.92 #m/s
pressure = 1.7e5 #Pa





[GlobalParams]
  rdg_slope_reconstruction = full
  initial_p = ${pressure}
  initial_vel = ${V_in}
  initial_T = ${T_in}


  closures = thm_closure
  fp = fp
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
  


[]

[Preconditioning]
  [SMP]
    type = SMP
    full = true
  []
[]

[Executioner]
  type = Steady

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

