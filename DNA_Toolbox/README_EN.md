# DNA Toolbox

DNA Toolbox is a MATLAB-based simulation toolkit for the study of stochastic DNA synthesis dynamics. It models sequence generation by accounting for stochastic particle motion, sequence-context-dependent affinities, and relative binding weights. The toolkit is intended for numerical investigations of stochastic synthesis models and comparative analyses of simulation results.

## 1. System Requirements

- Tested MATLAB version: R2021b.
- Statistics and Machine Learning Toolbox is required for distance calculations and random sampling.
- Download the complete `DNA_Toolbox` directory, including its subdirectories, and select it as the Current Folder in MATLAB.

The entry point, `main.m`, temporarily adds the `config/` subdirectory to the MATLAB search path and restores the original path upon termination. Manual path configuration is unnecessary for routine use.

## 2. Quick Start

| Mode | Command | Functionality |
| --- | --- | --- |
| Test | `main('test')` | Display the default parameters, execute a demonstration simulation, and visualize particle motion in real time. |
| Simulation | `main('simulation')` | Perform a stochastic simulation using a specified or default nucleotide input composition. |
| Optimization | `main('optimization')` | Evaluate candidate input compositions within specified ranges and identify the candidate with the lowest model score. |

Invoking `main` without arguments is equivalent to invoking `main('test')`.

## 3. Operating Modes

### 3.1 Test — Demonstration of the Default Model

```matlab
result = main('test');
```

The program displays the simulation and optimization parameters, then performs a stochastic simulation using the default model configuration and an equimolar input composition of A, T, C, and G (0.25 each). Particle positions are visualized dynamically throughout the simulation.

- In the upper panel, small colored dots represent free particles and black crosses indicate open sites. Upon incorporation, the selected particle disappears from the free particle display. A filled circle with a black outline marks the corresponding backbone site, with color indicating the incorporated nucleotide (A, T, C, or G).
- At the end of each cycle, the upper panel hides the remaining free particles and displays the incorporated bases for one second. The lower panel records nucleotide identity by backbone index (column) and cycle (row). White cells indicate pending incorporation.
- The title reports the phase, cycle, computational step, and number of occupied sites. Rendering and display pauses leave the simulation step count and particle coordinates unchanged.
- The default demonstration comprises 30 synthesis cycles and may therefore require substantial computation time. Closing the figure terminates visualization while the simulation continues.

Test mode uses the internal default configuration, disregards any supplied `options` structure, and does not save the results.

`config.binding_weights` specifies relative sampling weights in A, T, C, G order and defaults to `[0.4 0.6 0.4 0.48]`. The first step eligible for incorporation in each cycle is `config.incorporation_start_step` (default 900). Simulation and Optimization modes accept both settings via `options.config`.

The default configurations can also be inspected directly from the toolkit directory without launching the complete demonstration.

```matlab
addpath('config')
[config, config_opti] = config_build();
disp(config)
disp(config.affinity)
disp(config_opti)
```

### 3.2 Simulation — Single Simulation with a Specified Input Composition

```matlab
result = main('simulation');
```

By default, the simulation uses the model parameters defined in `config_default.m`. The current default input composition specified in `run_process.m` is `[0.3 0.2 0.3 0.2]`, ordered as A, T, C, and G. Omitting the second argument initiates the simulation with the default configuration.

A custom input composition can be specified through the four fractions in `options.input_ratios`, as illustrated below.

```matlab
options.input_ratios = [0.25 0.25 0.25 0.25];
result = main('simulation', options);
```

The input composition must satisfy the following requirements.

- The nucleotide order is fixed as A, T, C, and G.
- Each fraction must lie in the closed interval [0, 1].
- The sum of the four fractions must equal 1 within a numerical tolerance of 1e-6.
- Input can be supplied as a four-element numeric vector or as a string with values separated by spaces, ASCII commas, or full-width commas.
- Omitting `input_ratios` invokes the default input composition. Explicitly providing an empty array triggers an input-validation error.

The function `run_process` converts the input fractions into integer particle counts and distributes any remaining particles using the largest-remainder method, thereby maintaining a total of `total_base` particles per synthesis cycle. The returned results record the requested input fractions, the actual particle counts, and the nucleotide fractions in the simulated sequences.

### 3.3 Optimization — Model-Based Comparative Evaluation

```matlab
result = main('optimization');
```

The program supplies `config` and `config_opti` to the existing `optimize_dna_synthesis.m` function, which performs repeated stochastic simulations and evaluates the candidate compositions defined by the configuration.

The input compositions in this mode are governed by the optimization configuration. A single-simulation `input_ratios` argument is unnecessary. The default optimization entails a substantially greater computational workload than a single Simulation run.

The evaluation metric is the Kullback–Leibler (KL) divergence averaged across sequence positions. For each candidate, the scores from repeated simulations are further averaged. The returned `best_score` represents the lowest mean score among the evaluated candidates. This metric quantifies the deviation of the simulated position-specific nucleotide distributions from a uniform distribution. It does not assess independence between adjacent positions or the overall randomness of complete sequences.

## 4. Parameter Configuration

### 4.1 Default Configuration

All default model and optimization parameters are defined in [config/config_default.m](config/config_default.m). Users may modify this file directly or temporarily override individual fields through the `options` structure. The latter approach allows a consistent baseline configuration to be maintained across multiple runs.

### 4.2 Direct Configuration via a MATLAB Structure

```matlab
[result, saved_file] = main(mode, options);
```

The `options` argument is a scalar MATLAB structure supporting the following fields.

| Field | Description | Default Behavior |
| --- | --- | --- |
| `options.config` | Temporarily overrides model parameters. | Use all default model parameters. |
| `options.opti` | Temporarily overrides optimization parameters. | Use all default optimization parameters. |
| `options.override` | Enables interactive parameter modification before execution. | `false` |
| `options.input_ratios` | Specifies nucleotide input fractions for a single Simulation run. | Use the default fractions in `run_process`. |
| `options.save` | Controls result saving or specifies the output path. | `false` |

When parameters are supplied directly, their field names must match those defined in the corresponding default configuration. Omitted fields retain their default values. Simulation merges model parameters from `options.config`, whereas Optimization merges parameters from both `options.config` and `options.opti`. Configuration groups that are irrelevant to the selected mode are ignored by the current entry point, including `options.opti` in Simulation mode.

The legacy field `options.observed` has been discontinued in the current workflow. Supplying this field triggers an unknown-field error. The current interface does not accept experimental observation data.

### 4.3 Interactive Parameter Modification

To modify parameters interactively in the MATLAB Command Window before running the model, set `options.override = true`.

```matlab
options.override = true;
result = main('simulation', options);
```

The program displays the following prompt.

```text
Enter parameter structure:
```

Enter a standard MATLAB structure at the prompt, for example,

```matlab
struct('num_cycles', 2)
```

The function `input_list` identifies matching parameter names, applies the supplied values to temporary configurations, and commits the changes only after successful validation by `config_check`.

- Simulation matches fields in `config` only.
- Optimization matches fields in both `config` and `config_opti`.
- Unrecognized fields are ignored. If a recognized field contains an invalid value, the program requests a new input and retains the preceding configuration.
- Parameter names are entered directly in the interactive structure, without nesting them under `config` or `opti`.
- The input composition and output location are still supplied through the top-level fields `options.input_ratios` and `options.save`.

The precedence of parameter assignments, from lowest to highest, is the default configuration, directly supplied overrides, and successfully validated interactive overrides.

## 5. Software Architecture

```text
DNA_Toolbox/
├── main.m
├── config/
│   ├── config_default.m
│   ├── config_build.m
│   ├── config_check.m
│   ├── input_list.m
│   ├── show_config.m
│   └── calu_affinity.m
├── run_process.m
├── run_simulation.m
├── optimize_dna_synthesis.m
├── figure_process.m
├── dna_choose.m
├── save_result.m
├── init_bp_position_junyun.m
├── init_position_dnaBackbone.m
├── position_of_dnaBackbone.m
├── force_attraction_calu2.m
├── build_occupied_grid.m
├── collision_detection_new.m
├── tests/
│   └── test_simulation.m
│   └── test_optimization.m
├── README.md
```

| File | Description |
| --- | --- |
| `main.m` | Unified entry point for mode selection, input configuration, and result storage. |
| `config/config_default.m` | Default model and optimization parameters. |
| `config/config_build.m` | Merging of default and user-defined configurations. |
| `config/config_check.m` | Parameter validation. |
| `config/input_list.m` | Interactive input of MATLAB structures and temporary parameter overrides. |
| `config/show_config.m` | Grouped display of simulation and optimization parameters. |
| `config/calu_affinity.m` | Normalization of the default affinity values. |
| `run_process.m` | Coordination of a single simulation, conversion of input fractions to integer particle counts, and result aggregation. |
| `run_simulation.m` | Simulation of particle motion, collisions, and stochastic binding events. |
| `optimize_dna_synthesis.m` | Existing workflow for candidate comparison and scoring. |
| `figure_process.m` | Dynamic visualization of free particles, backbone sites, and incorporation history. |
| `dna_choose.m` | Parsing of input fractions and statistical analysis of nucleotide distributions. |
| `save_result.m` | Storage of simulation results in MAT files. |
| `init_bp_position_junyun.m` | Initialization and resampling of particle positions. |
| `init_position_dnaBackbone.m` | Initialization of DNA backbone positions. |
| `position_of_dnaBackbone.m` | Updating DNA backbone positions between synthesis cycles. |
| `force_attraction_calu2.m` | Calculation of forces associated with adjacent-nucleotide affinities. |
| `build_occupied_grid.m` | Construction of the sparse particle-occupancy grid. |
| `collision_detection_new.m` | Grid-based collision detection and particle-position adjustment. |
| `tests/test_simulation.m` | Automated test script of simulation mode that requires adaptation to the current interface. |
| `tests/test_optimization.m` | Automated test script of optimization mode that requires adaptation to the current interface. |
