function show_config(config, config_opti)

pool = {'box_width', 'box_height', 'backbone_interval'};

run = {'num_cycles', 'num_backbone', 'total_base'};

binding = {'binding_weights', 'incorporation_start_step', ...
           'binding_distance'};

excluded = [pool, run, binding, {'affinity', 'max_steps'}];

disp('======== Pool geometry ========')
disp(rmfield(config, setdiff(fieldnames(config), pool)))

disp('======== Synthesis settings ========')
disp(rmfield(config, setdiff(fieldnames(config), run)))


disp('======== Binding settings ========')
disp(rmfield(config, setdiff(fieldnames(config), binding)))

disp('======== Affinity values ========')
disp(config.affinity)

disp('======== Runtime settings ========')
fprintf('Maximum steps per cycle: %d\n', config.max_steps)

disp('======== Optimization settings ========')
disp(config_opti)

end