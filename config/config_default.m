function [config,config_opti] = config_default()

% Pool geometry
config.backbone_interval = 8;
config.box_width = 400;
config.box_height = 30;

% Run size
config.num_cycles = 30;
config.total_base = 600;
config.num_backbone = 50;

% Particle motion
config.radius = 0.01;
config.m = 0.03;

%binding para
config.max_steps = 100000;

config.dt = 0.1;

config.lambda = 5;

config.dist_threshold = 30;

config.sigma = 2;

config.r0 = 30;

config.k = 3;

config.lambda_re = 2 * config.radius;

alpha = 1;

config.binding_weights = [0.4, 0.6, 0.4, 0.48].^alpha; % Relative weights in A T C G order

config.incorporation_start_step = 900; % First step eligible for incorporation

config.binding_distance = 7.5;

affinity = struct('AA', 0.555, 'AT', 0.002, 'AC', 0.112, 'AG', -0.425, ...
                 'TA', 0.265, 'TT', 0.189, 'TC', -0.004, 'TG', -0.3, ...
                 'CA', 0.8, 'CT', -0.237, 'CC', -0.325, 'CG', -0.118, ...
                 'GA', -0.1, 'GT', -0.0126, 'GC', 0.13, 'GG', 0.01);
config.affinity = calu_affinity(affinity);

% Optimization settings
config_opti.G_range = 0.16:0.03:0.25;
config_opti.T_range = 0.16:0.03:0.25;
config_opti.A_range = 0.25:0.03:0.31;
config_opti.epsilon = 1e-10;
config_opti.num_iter = 3;

end

