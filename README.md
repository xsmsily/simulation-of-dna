# DNA Toolbox

DNA Toolbox 是一个 MATLAB DNA 随机合成动力学模拟工具包。它通过粒子随机运动、序列上下文相关的亲和力和相对结合权重等参数来模拟序列生成过程，供随机合成模型的数值研究与结果比较使用。

## 1. 运行环境

- 已用于测试的环境为 MATLAB R2021b。
- 需要 Statistics and Machine Learning Toolbox，程序使用其中的距离计算和随机抽样函数。
- 下载并保留整个 `DNA_Toolbox` 文件夹及其子目录。在 MATLAB 的 Current Folder 中进入该文件夹。

`main.m` 会临时添加 `config/` 子目录到 MATLAB 搜索路径，并在退出时恢复原路径。正常使用无需手动添加路径。

## 2. 快速开始

| 模式 | 命令 | 功能 |
| --- | --- | --- |
| Test | `main('test')` | 查看默认参数，执行一次演示模拟，并实时显示粒子运动 |
| Simulation | `main('simulation')` | 使用指定或默认的投入配比进行一次随机模拟 |
| Optimization | `main('optimization')` | 遍历给定范围内的投入配比，寻找最优 |

运行 `main` 与 `main('test')` 等效。


## 3. 三种模式详解

### 3.1 Test · 默认模型演示

```matlab
result = main('test');
```

程序展示模拟参数和优化参数，然后使用默认模型配置以及等配比（A、T、C、G 各 0.25）执行一次模拟，同时绘制动态图。

- 上图用彩色小点表示自由粒子，黑色 × 表示空位。掺入后，入选粒子从自由粒子中隐藏，相应骨架位点显示带黑边的彩色实心圆。颜色表示实际掺入的 A、T、C 或 G。
- 每个周期完成后，上图隐藏其余自由粒子，保留本轮掺入结果 1 秒。下图按骨架编号（列）和周期（行）记录掺入结果，白色表示尚未掺入。
- 标题显示当前阶段、周期、步数和已占用位点数。绘图及停留时间不改变模拟步数或粒子坐标。
- 默认演示包含 30 个周期，运行时间可能较长。关闭图窗会停止绘图，计算仍会继续。

Test 模式使用内部默认配置，不读取传入的 `options`，也不保存结果。

`config.binding_weights` 是按 A、T、C、G 排列的相对抽样权重，默认为 `[0.4 0.6 0.4 0.48]`。`config.incorporation_start_step` 指每个周期首次允许掺入的步数，默认为 900。Simulation 和 Optimization 模式可通过 `options.config` 覆盖这两项。

如果只需要查看参数，可以直接在当前文件夹中执行以下命令，避免启动完整演示。

```matlab
addpath('config')
[config, config_opti] = config_build();
disp(config)
disp(config.affinity)
disp(config_opti)
```

### 3.2 Simulation · 指定配比的单次模拟

```matlab
result = main('simulation');
```

默认使用 `config_default.m` 定义的模型参数。当前 `run_process.m` 中的默认投入配比为 `[0.3 0.2 0.3 0.2]`，顺序是 A、T、C、G。省略第二个参数时直接执行模拟。

如需指定投入配比，可以通过 `options.input_ratios` 传入四项比例。沿用第 2 节的小规模示例中的 `options` 即可测试自定义输入。

```matlab
options.input_ratios = [0.25 0.25 0.25 0.25];
result = main('simulation', options);
```

输入要求如下。

- 顺序固定为 A、T、C、G。
- 每项应为 0 到 1 之间的比例，允许零值。
- 四项之和应为 1，允许的数值误差为 1e-6。
- 支持四项数字组成的向量，也支持用空格、英文逗号或中文逗号分隔的字符串。
- 省略 `input_ratios` 会使用默认值。显式传入空数组会触发比例校验错误。

`run_process` 将比例换算为整数粒子数，并按最大余数法分配剩余粒子，保持每轮的总粒子数为 `total_base`。输出同时记录请求的比例、实际投入数量和生成结果的比例。

### 3.3 Optimization · 模型评分比较

```matlab
result = main('optimization');
```

程序使用 `config` 和 `config_opti`，调用已有的 `optimize_dna_synthesis.m`，按照配置中的候选组合进行重复模拟和评分。

本模式使用的输入由优化配置管理，无需提供单次模拟的 `input_ratios`。默认配置的计算量明显大于一次 Simulation，完整运行可能需要较长时间。

评分采用各序列位置的 KL 散度并取平均值。同一候选组合的多次结果再取平均，`best_score` 为候选范围内的最低平均评分。这一指标描述各位置的模拟分布接近均匀分布的程度，尚未评价相邻位置的独立性或完整序列的随机性。

## 4. 参数设置方式

### 4.1 默认配置

所有模型及优化默认值均定义在 [config/config_default.m](config/config_default.m)。用户可以直接编辑该文件，也可以通过 `options` 临时覆盖字段，方便在多次运行之间保留统一的默认配置。

### 4.2 结构体直接传参

```matlab
[result, saved_file] = main(mode, options);
```

`options` 为标量结构体，支持以下字段。

| 字段 | 用途 | 默认行为 |
| --- | --- | --- |
| `options.config` | 临时覆盖模型参数 | 使用全部默认值 |
| `options.opti` | 临时覆盖优化参数 | 使用全部默认值 |
| `options.override` | 是否在运行前进行交互式参数覆盖 | `false` |
| `options.input_ratios` | 单次 Simulation 的投入比例 | 使用 `run_process` 的默认值 |
| `options.save` | 是否保存或指定保存路径 | `false` |

直接传参的参数字段必须与默认配置中的名称一致。省略的字段沿用默认值。Simulation 只合并 `options.config` 中的模型参数，Optimization 同时合并 `options.config` 与 `options.opti`。现有入口会忽略模式无需使用的配置组，例如 Simulation 中的 `options.opti`。

早期版本的 `options.observed` 已退出本版主流程，传入该字段会触发未知字段错误。当前接口不接收实验观测数据。

### 4.3 手动输入结构体

如果希望在代码运行时通过 Command Window 修改参数，可以设置 `options.override = true`，例如在第 2 节示例的 `options` 上继续运行。

```matlab
options.override = true;
result = main('simulation', options);
```

程序显示：

```text
Enter parameter structure:
```

在提示后输入一个普通的 MATLAB 结构体，例如：

```matlab
struct('num_cycles', 2)
```

`input_list` 自动查找匹配的字段，并先写入临时配置，完成 `config_check` 合法性检查后才提交修改。

- Simulation 仅匹配 `config` 的字段。
- Optimization 同时匹配 `config` 和 `config_opti` 的字段。
- 未知字段被忽略。如果匹配字段中的值非法，程序会提示重新输入，原配置继续保留。
- 交互结构体直接填写参数名称，无需嵌套 `config` 或 `opti`。
- 投入配比和保存路径仍通过顶层 `options.input_ratios` 和 `options.save` 提供。

参数应用顺序为默认配置 → 直接传入的结构体 → 成功通过检查的交互覆盖。


## 5. 文件结构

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
│   └── test_main.m
└── README.md
```

| 文件 | 功能 |
| --- | --- |
| `main.m` | 统一入口，选择模式，组织输入与保存 |
| `config/config_default.m` | 模型和优化参数的默认值 |
| `config/config_build.m` | 合并默认配置与用户配置 |
| `config/config_check.m` | 参数合法性检查 |
| `config/input_list.m` | 手动输入结构体和参数临时覆盖 |
| `config/show_config.m` | 分组显示模拟与优化参数 |
| `config/calu_affinity.m` | 默认亲和力归一化 |
| `run_process.m` | 组织单次模拟、配比转整数数量、汇总结果 |
| `run_simulation.m` | 粒子运动、碰撞与随机结合过程 |
| `optimize_dna_synthesis.m` | 原有候选比较及评分流程 |
| `figure_process.m` | 动态显示自由粒子、骨架位点和各周期的掺入结果 |
| `dna_choose.m` | 输入比例解析、碱基分布统计 |
| `save_result.m` | MAT 文件保存 |
| `init_bp_position_junyun.m` | 粒子初始位置生成和重采样 |
| `init_position_dnaBackbone.m` | 骨架初始位置 |
| `position_of_dnaBackbone.m` | 周期间骨架位置更新 |
| `force_attraction_calu2.m` | 与相邻碱基亲和力相关的作用力计算 |
| `build_occupied_grid.m` | 构建粒子占用的稀疏网格 |
| `collision_detection_new.m` | 网格碰撞检测及位置处理 |
| `tests/test_main.m` | 自动测试脚本，仍需适配当前接口 |

