# PCB Microstrip EM Field Simulation (MATLAB + FEMM 5)

Automated MATLAB scripts for generating, solving, and analyzing 2D electrostatic (E) and magnetostatic/quasi-static (B) fields around microstrip PCB geometries using [FEMM 5](https://www.femm.info/).

<img width="500" alt="Circular loop E-field density plot" src="https://github.com/user-attachments/assets/e415246f-e37a-41e1-bad9-d29d22f83626" />

<br>Add FEMM's MATLAB API to your path before running:
```matlab
  addpath('C:\femm-qt\mfiles');
```

## Repository Structure 

* `draw_traces.m` — Draws rectangular trace cross-sections and assigns conductor/circuit properties.
* `generate_E_model.m` — Builds and saves planar or axisymmetric electrostatics models (`.fee`).
* `generate_B_model.m` — Builds and saves planar or axisymmetric magnetics models (`.fem`).
* `analyze_femm_line.m` — Runs the FEMM solver and extracts E or B field profiles across one or more heights y.
* `plot_field_profiles.m` — Plots extracted field magnitudes (|E| in kV/m or |B| in µT) versus position.

## Setup Parameters

All lengths are in **millimeters**. Default stackup models a 1 oz/ft² copper trace 1.0 mm wide, 0.035mm thick) on a 1.6 mm FR-4 substrate (ε<sub>r</sub> = 4.4) above a ground plane:

```matlab
cfg.w       = 1.0;    % Trace width [mm]
cfg.t       = 0.035;  % Copper thickness [mm] (1 oz)
cfg.h       = 1.6;    % FR-4 substrate height [mm]
cfg.depth   = 50.0;   % Trace length into the page [mm] (planar mode)
cfg.freq_Hz = 0;      % Frequency [Hz] (0 = DC; >0 for AC skin effect)

```

## Example Geometry Configurations

### 1. Single Planar Microstrip

```matlab
cfg.probType  = 'planar';
cfg.x_centers = [0];
cfg.V_traces  = [5.0];
cfg.I_traces  = [1.0];

```

### 2. Parallel Differential Pair (2 Strips, 2 mm Pitch)

```matlab
cfg.probType  = 'planar';
cfg.x_centers = [-1.0, 1.0];
cfg.V_traces  = [2.5, -2.5];
cfg.I_traces  = [1.0, -1.0];

```

### 3. n Concentric Circular Loops (Axisymmetric)

```matlab
n = 3; R_start = 10; d = 2.0;
cfg.probType  = 'axi';
cfg.x_centers = R_start + (0:n-1) * d;
cfg.V_traces  = 5.0 * ones(1, n);
cfg.I_traces  = 1.0 * ones(1, n);

```

## Usage: Generate, Analyze, and Plot

```matlab
addpath('C:\femm-qt\mfiles');
openfemm(1); % 0 to show FEMM GUI

% Generate .fee and .fem files
generate_E_model(fullfile(pwd, 'model_E.fee'), cfg);
generate_B_model(fullfile(pwd, 'model_B.fem'), cfg);

% Sample fields across heights y above the ground plane
r_vec     = linspace(-15, 15, 301); % Use linspace(0, 30, 301) for 'axi' example
y_heights = [2.0, 3.0, 5.0];        % Sampling heights [mm]

res_E = analyze_femm_line(fullfile(pwd, 'model_E.fee'), r_vec, y_heights);
res_B = analyze_femm_line(fullfile(pwd, 'model_B.fem'), r_vec, y_heights);

closefemm();

% Plot results
figure('Color', 'w');
subplot(2, 1, 1);
plot_field_profiles(res_E, 'Electric Field Magnitude vs. Height');
subplot(2, 1, 2);
plot_field_profiles(res_B, 'Magnetic Field Magnitude vs. Height');

```
