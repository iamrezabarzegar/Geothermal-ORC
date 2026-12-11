# Geothermal Organic Rankine Cycle

Energy and exergy analysis of a simple subcritical organic Rankine cycle (ORC) that receives 100 kW of heat from a geothermal source at 120 °C. The working fluid evaporates at 80 °C with 10 K of superheat and condenses at 35 °C. I solved the base case with R245fa first by hand from property tables, then in MATLAB with real-fluid properties from NIST REFPROP, and repeated the MATLAB analysis for R600a (isobutane), n-pentane and R134a.

For R245fa the cycle delivers 8.702 kW of net power, a thermal efficiency of 8.70% and a second-law efficiency of 36.01%. The hand solution agrees with the REFPROP solution within 0.11% on every nonzero quantity compared.

![Layout of the simple ORC: pump, evaporator heated by the geothermal source, turbine and condenser, with the state numbers](docs/images/orc-layout.png)

## The model

States 1 to 4 are the condenser exit (saturated liquid at 35 °C), the pump exit, the turbine inlet (80 °C saturation plus 10 K of superheat) and the turbine exit. The mass flow follows from the heat input, and the powers and efficiencies from the four enthalpies:

$$\dot m = \frac{\dot Q_{in}}{h_3 - h_2}, \qquad \dot W_{net} = \dot m \left[\left(h_3 - h_4\right) - \left(h_2 - h_1\right)\right], \qquad \eta_{th} = \frac{\dot W_{net}}{\dot Q_{in}}$$

The second-law efficiency compares the net power with the exergy of the heat at the source temperature $T_H$ = 120 °C, with the dead state at $T_0$ = 25 °C:

$$\eta_{II} = \frac{\dot W_{net}}{\dot Q_{in} \left(1 - T_0 / T_H\right)}$$

The problem specified the R245fa turbine outlet temperature, 58.61 °C. From it I inferred a turbine isentropic efficiency of 0.7999 and held that value fixed for the other fluids. The exergy destroyed in the pump, evaporator, turbine and condenser closes the exergy balance to round-off.

![T-s diagram of the R245fa cycle with the saturation dome, drawn by the MATLAB script from REFPROP properties](docs/images/ts-diagram-r245fa.png)

## Results for four working fluids

| Fluid | Low / high pressure (kPa) | Mass flow (kg/s) | Net power (kW) | Thermal efficiency | Second-law efficiency | Exergy destroyed (kW) |
|:--|:--|--:|--:|--:|--:|--:|
| R245fa | 211.7 / 789.3 | 0.4399 | 8.702 | 8.70% | 36.01% | 15.46 |
| R600a | 464.8 / 1343.8 | 0.2527 | 8.549 | 8.55% | 35.38% | 15.62 |
| n-pentane | 97.7 / 368.0 | 0.2222 | 8.764 | 8.76% | 36.27% | 15.40 |
| R134a | 887.0 / 2633.2 | 0.5116 | 8.451 | 8.45% | 34.98% | 15.71 |

- n-pentane gives the highest net power, 0.71% above R245fa, mainly because its pump work is the smallest. It also needs 2.12 times the turbine outlet volume flow of R245fa, and it condenses below atmospheric pressure.
- For R245fa, 65.5% of the 15.46 kW of exergy destruction occurs in the evaporator, where heat crosses the largest temperature difference.
- The differences between fluids are small and rest on one turbine efficiency for all of them. An independent cross-check with CoolProp, made for the report, gives the same ranking.

![Net power and turbine outlet volume flow for R245fa, R600a, n-pentane and R134a](docs/images/net-power-and-volume-flow.png)

![Exergy destroyed in the pump, evaporator, turbine and condenser for each fluid](docs/images/exergy-destruction-by-component.png)

## Running it

The script needs MATLAB and NIST REFPROP 9.x, which is licensed software and is not included here. Install REFPROP, copy its MATLAB interface files (`refpropm.m`, `rp_proto.m`, `rp_proto64.m` and the 64-bit DLL) into this folder, and run:

```matlab
ProjectPhaseOne
```

The script prints the state table and the energy and exergy results for each fluid, the same text as [`results/output-log.txt`](results/output-log.txt), and draws the three figures in `results/`. I ran it with MATLAB R2023b and REFPROP 9.

## Repository layout

| Path | Contents |
|:--|:--|
| `ProjectPhaseOne.m` | Cycle model, energy and exergy analysis for the four fluids, and the plots |
| `results/` | Printed output of the script and its three figures |
| `original/phase-1-report.pdf` | The report I submitted for Phase 1, with the hand solution |
| `docs/` | Project report (PDF and Word) and the figures used here |

## Report

[docs/Geothermal ORC - Project Report.pdf](docs/Geothermal%20ORC%20-%20Project%20Report.pdf) ([Word version](docs/Geothermal%20ORC%20-%20Project%20Report.docx)) covers the hand solution, the REFPROP model, the comparison of the four fluids and the limitations of a single turbine efficiency.

Course project for Renewable Energies (instructor: Dr. Mohamad Ali Bijarchi), Sharif University of Technology, October to November 2026 (Phase 1).

## License

MIT License. See [LICENSE](LICENSE).

---

Reza Barzegar, B.Sc. student in Mechanical Engineering, Sharif University of Technology · [github.com/iamrezabarzegar](https://github.com/iamrezabarzegar)
