
% 
% % curr_model = [];
% % curr_model.name = 'RLWM';
% % curr_model.pnames = {'alphaRL','stick','rho','forget','epsilon','biasWM','biasRL','r0','x','K'};
% % curr_model.pfixed = [0 0 0 0 0 1 1 1 0 0];
% % curr_model.fixedvalue = [nan nan nan nan nan 1 0 1 nan nan];
% % curr_model.thetamapping = [1 2 3 4 5 nan nan nan 6 7];
% % curr_model.pMin = [0 -1 0 0 0 0];
% % curr_model.pMax = [1 1 1 1 1 1];
% % curr_model.interact = 0;
% % curr_model.value = 1;
% % curr_model.ID = 'WM RL 0';
% %1,4
% % curr_model = [];
% % curr_model.name = 'RLWM';
% % curr_model.pnames = {'alphaRL','stick','rho','forget','epsilon','biasWM','biasRL','r0','x','K'};
% % curr_model.pfixed = [0 0 0 0 0 1 1 1 0 0];
% % curr_model.fixedvalue = [nan nan nan nan nan 0.5 0.5 1 nan nan];
% % curr_model.thetamapping = [1 2 3 4 5 nan nan nan 6 7];
% % curr_model.pMin = [0 0 0 0 0 0];
% % curr_model.pMax = [1 1 1 1 1 1];
% % curr_model.interact = 0;
% % curr_model.value = 1;
% % curr_model.ID = 'WM1 RL1 0';
% % curr_model = [];2
% % curr_model.name = 'RLWM';
% % curr_model.pnames = {'alphaRL','stick','rho','forget','epsilon','biasWM','biasRL','r0','x','K'};
% % curr_model.pfixed = [0 0 0 0 0 0 1 1 0 0];
% % curr_model.fixedvalue = [nan nan nan nan nan nan 0 0 nan nan];
% % curr_model.thetamapping = [1 2 3 4 5 6 nan nan 7 8];
% % % curr_model.pMin = [0.1 -1 0 0.05 0.03 0 0.05];
% % % curr_model.pMax = [0.4 1 1 0.7 0.1 1 0.2];
% % curr_model.pMin = [0.01 -1 0.05 0 0.15 0 0.05];
% % curr_model.pMax = [0.1 1 0.13 0.8 1 1 0.1];
% % curr_model.interact = 0;
% % curr_model.value = 1;
% % curr_model.ID = 'WM RL0 0';
% % curr_model = [];
% % curr_model.name = 'RLWM';
% % curr_model.pnames = {'alphaRL','stick','rho','forget','epsilon','biasWM','biasRL','r0','x','K'};
% % curr_model.pfixed = [0 0 0 0 0 1 1 1 0];
% % curr_model.fixedvalue = [nan nan nan nan nan 1 1 0 nan nan];
% curr_model = [];
% curr_model.name = 'RLWM';
% curr_model.pnames = {'alphaRL','stick','rho','forget','epsilon','biasWM','biasRL','beta','r0'};
% curr_model.pfixed = [0 0 0 0 0 1 1 0 0];
% curr_model.fixedvalue = [nan nan nan nan nan 1 1 nan nan];
% curr_model.thetamapping = [1 2 3 4 5 nan nan 6 7];
% % curr_model.pMin = [0 0.1 0.1 0.43 0 0 0.4];
% % curr_model.pMax = [0 0.1 0.1 0.43 1 1 0.4];3333
% curr_model.pMin = [0.1 -1 0.1 0.1 0.1 1 0.1];
% curr_model.pMax = [1 1 1 1 1 20 1];
% curr_model.interact = 0;
% curr_model.value = 1;
% curr_model.ID = 'WM0 RL1 r0';
% 
% 
% 
% Ms{1} = curr_model;
% % options = optimoptions('fmincon', 'Display', 'off');
% % options = optimoptions('fmincon', 'Algorithm', 'interior-point', 'MaxIterations', 100000);
% 
% % options = optimoptions('fmincon', ...
% %     'Algorithm', 'sqp', ...  
% %     'MaxIterations', 1000000, ...
% %     'MaxFunctionEvaluations', 1e5, ...
% %     'OptimalityTolerance', 1e-8, ...
% %     'StepTolerance', 0, ...
% %     'Display', 'iter-detailed');
% options = optimoptions('fmincon', ...
%     'Algorithm', 'sqp', ...  
%     'MaxIterations', 1000000, ...
%     'MaxFunctionEvaluations', 1e5, ...
%     'OptimalityTolerance', 1e-20, ...
%     'StepTolerance', 1e-2, ...
%     'Display', 'iter-detailed');
% niter =1000;
% fit_model = Ms{1};
% 
% participants = [6]; % Define participant IDs
% blocks = [2]; % Define block numbers
% 
% for participant = participants
%     for block = blocks
% 
% 
%         % Load participant-specific data
%         filename = sprintf('lab%d_%d.xlsx', participant, block);
%         % filename = sprintf('simulated_data.xlsx');
%         expe_data = readmatrix(filename);
%         data = expe_data;
% 
%         % Initialize fitting parameters
%         sofar = [];
%         j = 0;
%         npar = length(curr_model.pMin);
%         pars = repmat(curr_model.pMin, niter, 1) + rand(niter, npar) .* repmat(curr_model.pMax - curr_model.pMin, niter, 1);
% 
%         for K = [4]
%             % Define the objective function
%             isrewarding = [1, 0, 0, 1, 1, 0, 1, 0];
%             repl = [2, 0, 0, 4, 8, 0, 16, 0];
%             myfitfun = @(p) RLWM(p, K, data, fit_model, isrewarding, repl);
% 
%             % Optimization loop
%             for it = 1:niter
%                 participant
%                 it
%                 par = pars(it, :);
%                 j = j + 1;
%                 options = optimoptions('fmincon', ...
%                     'Algorithm', 'sqp', ...  
%                     'MaxIterations', 10000, ...
%                     'MaxFunctionEvaluations', 1e5, ...
%                     'OptimalityTolerance', 1e-20, ...
%                     'StepTolerance', 1e-10, ...
%                     'TypicalX', ones(size(par)), ... % Now valid
%                     'Display', 'iter-detailed');
%                 [p, fval,exitflag,output,lambda,grad,hessian] = fmincon(myfitfun, par, [], [], [], [], curr_model.pMin, curr_model.pMax, [], options);
%                 sofar(j, :) = [p, K, fval];
%             end
%         end
% 
%         %% Store information
%         sofar
%         [llh, i] = min(sofar(:, end))
%         param = sofar(i(1), 1:end - 1);
%         ntrials = size(data, 1);
% 
% 
%         % Compute AIC, BIC
%         AIC = 2 * llh + 2 * (length(param) + 1);
%         BIC = 2 * llh + log(ntrials) * (length(param) + 1);
%         AIC0 = -2 * log(1 / 3) * ntrials;
%         psr2 = (AIC0 - AIC) / AIC0;
% 
%         % Store fit measures and best fit params
%         fitmeasures(1,:) = [-llh AIC BIC psr2 AIC0];
%         fitparams(1,:) = param;
% 
%         % store for the models in a new folder to not overwrite my fits.
%         All_Params{1} = fitparams;
%         All_fits(:,:,1) = fitmeasures;
% 
%         % Save fit results separately
%         save_filename = sprintf('FitRLWM_datasetLab%d_%d', int32(participant), int32(block));
%         save(save_filename, 'Ms', 'All_Params', 'All_fits');
%         % save_filename = sprintf('sim_dta');
%         % save(save_filename, 'Ms', 'All_Params', 'All_fits');
%     end
% end
% curr_model = [];
% curr_model.name = 'RLWM';
% curr_model.pnames = {'alphaRL','stick','rho','forget','epsilon','biasWM','biasRL','beta','r0'};
% curr_model.pfixed = [0 0 0 1 1 1 1 1 1];
% curr_model.fixedvalue = [nan nan nan 0.1 0.1 1 1 20 0.1];
% curr_model.thetamapping = [1 2 3 nan nan nan nan nan nan];
% curr_model.pMin = [0.1 -1 0.1];
% curr_model.pMax = [1 1 1];
% curr_model.interact = 0;
% curr_model.value = 1;
% curr_model.ID = 'WM0 RL1 r0';
% 
% Ms{1} = curr_model;
% fit_model = Ms{1};
% 
% participants = [6];
% blocks = [2];
% 
% for participant = participants
%     for block = blocks
%         filename = sprintf('lab%d_%d.xlsx', participant, block);
%         expe_data = readmatrix(filename);
%         data = expe_data;
% 
%         K = 4;
%         isrewarding = [1, 0, 0, 1, 1, 0, 1, 0];
%         repl = [2, 0, 0, 4, 8, 0, 16, 0];
%         myfitfun = @(p) RLWM(p, K, data, fit_model, isrewarding, repl);
% 
%         % Custom multi-start setup
%         % Custom multi-start setup
%         % ... [previous code] ...
% 
%         % Custom multi-start setup
%         nStarts = 100;
%         best_llh = Inf;
%         best_param = [];
%         all_results = zeros(nStarts, length(curr_model.pMin) + 1);
% 
%         % Generate LHS initial points (ADD THIS)
%         par_samples = lhsdesign(nStarts, 3);
%         initial_points = par_samples .* (curr_model.pMax - curr_model.pMin) + curr_model.pMin;
% 
%         options = optimoptions('fmincon', ... 
%             'Algorithm', 'sqp', ...
%             'Display', 'none', ...
%             'MaxIterations', 1e5, ...
%             'MaxFunctionEvaluations', 1e5, ...
%             'OptimalityTolerance', 1e-20, ...
%             'StepTolerance', 1e-10);
% 
%         fprintf('Running %d optimization starts for participant %d block %d\n', nStarts, participant, block);
% 
%         for i = 1:nStarts
%             x0 = initial_points(i,:);  % MODIFIED LINE: Use LHS-based initial point
% 
%             [param, llh, exitflag] = fmincon(myfitfun, x0, [], [], [], [], curr_model.pMin, curr_model.pMax, [], options);
% 
%     % ... [rest of your loop remains unchanged] ...
% 
% % ... [remaining code] ...
% 
%             % Store results
%             all_results(i,:) = [param, llh];
% 
%             % Display progress
%             fprintf('Start %3d | LLH: %.4f | Params: %s\n', i, llh, mat2str(param, 4));
% 
%             % Track best result
%             if llh < best_llh
%                 best_llh = llh;
%                 best_param = param;
%             end
%         end
% 
%         % Calculate fit measures
%         ntrials = size(data, 1);
%         AIC = 2 * best_llh + 2 * (length(best_param) + 1);
%         BIC = 2 * best_llh + log(ntrials) * (length(best_param) + 1);
%         AIC0 = -2 * log(1 / 3) * ntrials;
%         psr2 = (AIC0 - AIC) / AIC0;
% 
%         fitmeasures(1,:) = [-best_llh AIC BIC psr2 AIC0];
%         fitparams(1,:) = best_param;
% 
%         All_Params{1} = fitparams;
%         All_fits(:,:,1) = fitmeasures;
% 
%         save_filename = sprintf('FitRLWM_datasetLab%d_%d', int32(participant), int32(block));
%         save(save_filename, 'Ms', 'All_Params', 'All_fits');
%     end
% end
% 
% 
% 


% function llh = debugRLWM(p, K, data, fit_model, isrewarding, repl)
%     rng(42); 
%     llh = RLWMmod(p, K, data, fit_model, isrewarding, repl);
%     disp(['Params: ', num2str(p), ' -> LLH: ', num2str(llh)]);
% end
% curr_model = [];
% curr_model.name = 'RLWM';
% curr_model.pnames = {'alphaRL','stick','rho','forget','betawm','betarl'};
% curr_model.pfixed = [0 0 0 0 0 0 0];
% curr_model.fixedvalue = [nan nan nan nan nan nan];
% curr_model.thetamapping = [1 2 3 4 5 6];
% curr_model.pMin = [0.1 -0.5 0.1 0.1 0.1 0.1];
% curr_model.pMax = [1 0.5 1 1 50 50];
% curr_model.interact = 0;
% curr_model.value = 1;
% curr_model.ID = 'WM0 RL1 r0';
% 
% Ms{1} = curr_model;
% fit_model = Ms{1};
% 
% participants = [5]; % Define participant IDs
% blocks = [2];       % Define block numbers
% 
% for participant = participants
%     for block = blocks
% 
%         % Load participant-specific data
%         filename = sprintf('lab%d_%d.xlsx', participant, block);
%         expe_data = readmatrix(filename);
%         data = expe_data;
% 
%         for K = 5
%             % Define the objective function
%             isrewarding = [1, 0, 0, 1, 1, 0, 1, 0];
%             repl = [2, 0, 0, 4, 8, 0, 16, 0];
% 
% 
%             myfitfun = @(p) debugRLWM(p, K, data, fit_model, isrewarding, repl);
% 
%             % GA options
%             ga_opts = optimoptions('ga', ...
%                 'MaxGenerations', 20, ...
%                 'MaxStallGenerations', 20, ...
%                 'PopulationSize', 100000, ...
%                 'FunctionTolerance', 1e-6, ...
%                 'Display', 'iter', ...
%                 'UseParallel', false);  % Set to true if you have Parallel Toolbox
% 
%             npar = length(curr_model.pMin);
% 
%             % Run GA
%             [best_p, best_fval] = ga(myfitfun, npar, [], [], [], [], ...
%                                       curr_model.pMin, curr_model.pMax, [], ga_opts);
% 
%             % Store result (equivalent to sofar)
%             sofar = [best_p, K, best_fval];
%         end
% 
%         %% Store information
%         [llh, i] = min(sofar(:, end));
%         param = sofar(i(1), 1:end - 2);
%         ntrials = size(data, 1);
% 
%         % Compute AIC, BIC
%         AIC = 2 * llh + 2 * (length(param) + 1);
%         BIC = 2 * llh + log(ntrials) * (length(param) + 1);
%         AIC0 = -2 * log(1 / 3) * ntrials;
%         psr2 = (AIC0 - AIC) / AIC0;
% 
%         % Store fit measures and best fit params
%         fitparams = ones(1,6);
%         fitmeasures(1,:) = [-llh AIC BIC psr2 AIC0];
% 
%         fitparams(1,:) = param;
% 
% 
%         % Store results
%         All_Params{1} = fitparams;
%         All_fits(:,:,1) = fitmeasures;
% 
%         % Save fit results
%         save_filename = sprintf('modFitRLWM_datasetLab%d_%d', int32(participant), int32(block));
%         save(save_filename, 'Ms', 'All_Params', 'All_fits');
%     end
% end
% function llh = debugRLWM(p, K, data, fit_model, isrewarding, repl)
% 
%     rng(80); 
%     llh = RLWMmod(p, K, data, fit_model, isrewarding, repl);
%     disp(['Params: ', num2str(p), ' -> LLH: ', num2str(llh)]);
% 
% end
% 
% % 
% curr_model = [];
% curr_model.name = 'RLWM';
% curr_model.pnames = {'alphaRL','stick','rho','forget','betawm','betarl','g'};
% curr_model.pfixed = [0 0 0 0 1 1 1];
% curr_model.fixedvalue = [nan nan nan 0.3 4.7 9.8 0.1];
% curr_model.thetamapping = [1 2 3];
% curr_model.pMin = [0.1 0.1 0.1];
% curr_model.pMax = [1 1 1];
% curr_model.interact = 0;
% curr_model.value = 1;
% curr_model.ID = 'WM0 RL1 r0';
% 
% Ms{1} = curr_model;
% fit_model = Ms{1};
% 
% participants = [6]; % Define participant IDs
% blocks = [2];       % Define block numbers
% 
% for participant = participants
%     for block = blocks
% 
%         % Load participant-specific data
%         % filename = sprintf('lab%d_%d.xlsx', participant, block);
%         filename = sprintf('simulated_data.xlsx');
%         expe_data = readmatrix(filename);
%         data = expe_data;
% 
%         for K = 5
%             K
%             % Define the objective function
%             isrewarding = [1, 0, 0, 1, 1, 0, 1, 0];
%             repl = [2, 0, 0, 4, 8, 0, 16, 0];
% 
%             myfitfun = @(p) debugRLWM(p, K, data, fit_model, isrewarding, repl);
% 
%             % PSO options
%             pso_opts = optimoptions('particleswarm', ...
%                 'SwarmSize', 30 , ...
%                 'MaxIterations',1000, ...
%                 'MaxStallIterations', 30, ...
%                 'FunctionTolerance', 1e-6, ...
%                 'Display', 'iter', ...
%                 'UseParallel', false);  % Set to true if Parallel Toolbox available
% 
%             npar = length(curr_model.pMin);
% 
%             % Run PSO
%             [best_p, best_fval] = particleswarm(myfitfun, npar, ...
%                                       curr_model.pMin, curr_model.pMax, pso_opts);
%             fmin_opts = optimoptions('fmincon', ...
%                 'Display', 'iter', ...
%                 'MaxIterations', 30, ...
%                 'OptimalityTolerance', 1e-6, ...
%                 'StepTolerance', 1e-8);
% 
%             [refined_p, refined_fval] = fmincon(myfitfun, best_p, [], [], [], [], ...
%                 curr_model.pMin, curr_model.pMax, [], fmin_opts);
% 
% % Store result
% sofar = [refined_p, K, refined_fval];
% 
%             % Store result
%             sofar = [best_p, K, best_fval];
%         end
% 
%         %% Store information
%         [llh, i] = min(sofar(:, end));
%         param = sofar(i(1), 1:end -2);
% 
%         ntrials = size(data, 1);
% 
%         % Compute AIC, BIC
%         AIC = 2 * llh + 2 * (length(param) + 1)
%         BIC = 2 * llh + log(ntrials) * (length(param) + 1);
%         AIC0 = -2 * log(1 / 3) * ntrials;
%         psr2 = (AIC0 - AIC) / AIC0;
% 
%         % Store fit measures and best fit params
%         fitparams = ones(1,3);
%         fitmeasures(1,:) = [-llh AIC BIC psr2 AIC0];
%         fitparams(1,:) = param;
% 
%         % Store results
%         All_Params{1} = fitparams;
%         All_fits(:,:,1) = fitmeasures;
% 
%         % Save fit results
%         save_filename = sprintf('sim_dta.mat');
%         save(save_filename);
%         % save_filename = sprintf('tttmodFitRLWM_datasetLab%d_%d', int32(participant), int32(block));
%         % save(save_filename, 'Ms', 'All_Params', 'All_fits');
%     end
% end


% curr_model = [];
% curr_model.name = 'RLWM';
% curr_model.pnames = {'alphaRL','stick','rho','forget','epsilon','beta'};
% curr_model.pfixed = [0 0 0 0 0 0];
% curr_model.fixedvalue = [nan nan nan nan nan nan];
% curr_model.thetamapping = [1 2 3 4 5 6];
% curr_model.pMin = [0.1 -1 0.1 0.1 0.1 0];
% curr_model.pMax = [1 1 0.7 1 1 300];
% curr_model.interact = 0;
% curr_model.value = 1;
% curr_model.ID = 'WM0 RL1 r0';
% 
% Ms{1} = curr_model;
% fit_model = Ms{1};
% 
% participants = [6];
% blocks = [2];
% 
% for participant = participants
%     for block = blocks
%         filename = sprintf('lab%d_%d.xlsx', participant, block);
%         expe_data = readmatrix(filename);
%         data = expe_data;
% 
%         K = 4;
%         isrewarding = [1, 0, 0, 1, 1, 0, 1, 0];
%         repl = [2, 0, 0, 4, 8, 0, 16, 0];
% 
%         myfitfun = @(p) RLWM(p, K, data, fit_model, isrewarding, repl);
% 
%         % ---- Use Particle Swarm Optimization ----
%         pso_opts = optimoptions('particleswarm', ...
%             'SwarmSize', 5000, ...
%             'MaxIterations', 10, ...
%             'MaxStallIterations', 30, ...
%             'FunctionTolerance', 1e-6, ...
%             'Display', 'iter', ...
%             'UseParallel', false);  % Set true if you have Parallel Toolbox
% 
%         npar = length(curr_model.pMin);
% 
%         fprintf('Running PSO for participant %d block %d\n', participant, block);
%         [best_param, best_llh] = particleswarm(myfitfun, npar, ...
%                                                curr_model.pMin, curr_model.pMax, pso_opts);
% 
%         % ---- Fit evaluation ----
%         ntrials = size(data, 1);
%         AIC = 2 * best_llh + 2 * (length(best_param) + 1)
%         BIC = 2 * best_llh + log(ntrials) * (length(best_param) + 1);
%         AIC0 = -2 * log(1 / 3) * ntrials;
%         psr2 = (AIC0 - AIC) / AIC0;
% 
%         fitmeasures(1,:) = [-best_llh AIC BIC psr2 AIC0];
%         fitparams(1,:) = best_param;
% 
%         % ---- Store results ----
%         All_Params{1} = fitparams;
%         All_fits(:,:,1) = fitmeasures;
% 
%         save_filename = sprintf('FitRLWM_datasetLab%d_%d', int32(participant), int32(block));
%         save(save_filename, 'Ms', 'All_Params', 'All_fits');
%     end
% end

function llh = debugRLWM(p, K, data, fit_model, isrewarding, repl)
    
    rng(80); 
    llh = RLWMmod(p, K, data, fit_model, isrewarding, repl);
    disp(['Params: ', num2str(p), ' -> LLH: ', num2str(llh)]);

end

% 
curr_model = [];
curr_model.name = 'RLWM';
curr_model.pnames = {'alphaRL','stick','rho','forget','betawm','betarl','g'};
curr_model.pfixed = [0 0 0 0 0 0 0];
curr_model.fixedvalue = [nan nan nan nan nan nan nan];
curr_model.thetamapping = [1 2 3 4 5 6 7];
% curr_model.pfixed = [0 0 0 1 1 1 1];
% curr_model.fixedvalue = [nan nan nan 0.3 4.7 9.8 0.1];
% curr_model.thetamapping = [1 2 3];
curr_model.pMin = [0 -0.5 0.3 0 1 1 -0.1];
curr_model.pMax = [1 1 1 1 70 70 1];
% curr_model.pMin = [0.1 0.1 0.1 ];
% curr_model.pMax = [0.96 1 1];
curr_model.interact = 0;
curr_model.value = 1;
curr_model.ID = 'WM0 RL1 r0';

Ms{1} = curr_model;
fit_model = Ms{1};

participants = [1]; % Define participant IDs
blocks = [2];       % Define block numbers

for participant = participants
    for block = blocks

        % Load participant-specific data
        filename = sprintf('lab%d_%d.xlsx', participant, block);
        % filename = sprintf('simulated_data.xlsx');
        expe_data = readmatrix(filename);
        data = expe_data;

        for K = 5
            % Define the objective function
            isrewarding = [1, 0, 0, 1, 1, 0, 1, 0];
            repl = [2, 0, 0, 4, 8, 0, 16, 0];

            myfitfun = @(p) debugRLWM(p, K, data, fit_model, isrewarding, repl);

            % PSO options
            npar = length(curr_model.pMin);

            % Surrogate optimizer bounds must be column vectors
            lb = curr_model.pMin(:);
            ub = curr_model.pMax(:);

            % Surrogate optimizer options
            sur_opts = optimoptions('surrogateopt', ...
            'MaxFunctionEvaluations', 500, ...
            'Display', 'iter', ...
            'PlotFcn', [], ...
            'UseParallel', false);  % Set to true if Parallel Toolbox is available

            % Run Surrogate Optimization
            [best_p, best_fval] = surrogateopt(myfitfun, lb, ub, sur_opts);
            fmin_opts = optimoptions('fmincon', ...
                'Display', 'iter', ...
                'MaxIterations', 300, ...
                'OptimalityTolerance', 1e-6, ...
                'StepTolerance', 1e-8);

            [refined_p, refined_fval] = fmincon(myfitfun, best_p, [], [], [], [], ...
                curr_model.pMin, curr_model.pMax, [], fmin_opts);



            % Store result
            sofar = [best_p, K, best_fval];
            % Store result
            sofar = [refined_p, K, refined_fval];
        end

        %% Store information
        [llh, i] = max(sofar(:, end));
        param = sofar(i(1), 1:end -2);

        ntrials = size(data, 1);

        % Compute AIC, BIC
        AIC = 2 * llh + 2 * (length(param) + 1)
        BIC = 2 * llh + log(ntrials) * (length(param) + 1);
        AIC0 = -2 * log(1 / 3) * ntrials;
        psr2 = (AIC0 - AIC) / AIC0;
        %% Multivariate Sensitivity Analysis
        n_samples = 200;  % number of points in sampling grid
        n_params = length(refined_p);
        param_names = fit_model.pnames(curr_model.thetamapping);  % Only free params
        % 
        % % Latin Hypercube Sampling in normalized space [0,1]
        % lhs_samples = lhsdesign(n_samples, n_params);
        % 
        % % Scale to parameter bounds
        % param_grid = zeros(n_samples, n_params);
        % for j = 1:n_params
        %     lbj = curr_model.pMin(j);
        %     ubj = curr_model.pMax(j);
        %     param_grid(:, j) = lbj + (ubj - lbj) * lhs_samples(:, j);
        % end
        % 
        % % Evaluate LLH at each point
        % llhs = zeros(n_samples, 1);
        % for s = 1:n_samples
        %     llhs(s) = RLWMmod(param_grid(s, :), K, data, fit_model, isrewarding, repl);
        % end
        % 
        % % Optional: normalize LLHs if needed
        % llh_min = min(llhs);
        % llhs_norm = llhs - llh_min;
        % 
        % % Save for plotting
        % Sensitivity.param_grid = param_grid;
        % Sensitivity.llhs = llhs;
        % Sensitivity.llhs_norm = llhs_norm;
        % Sensitivity.param_names = param_names;
        % 
        % save('sensitivity_analysis.mat', 'Sensitivity');
        % % Plot heatmaps for all 2D pairs (first 100 samples for visibility)
        % n_plot = min(100, n_samples);
        % figure;
        % k = 1;
        % for i = 1:n_params
        %     for j = i+1:n_params
        %         subplot(n_params-1, n_params-1, k);
        %         scatter(param_grid(1:n_plot,i), param_grid(1:n_plot,j), 40, llhs_norm(1:n_plot), 'filled');
        %         xlabel(param_names{i}); ylabel(param_names{j});
        %         title(sprintf('LLH by %s and %s', param_names{i}, param_names{j}));
        %         colorbar;
        %         k = k + 1;
        %     end
        % end

        % Store fit measures and best fit params
        fitparams = ones(1,7);
        fitmeasures(1,:) = [-llh AIC BIC psr2 AIC0];
        fitparams(1,:) = param;

        % Store results
        All_Params{1} = fitparams;
        All_fits(:,:,1) = fitmeasures;

        % Save fit results
        % save_filename = sprintf('sim_dta.mat');
        % save(save_filename);
        save_filename = sprintf('tttmodFitRLWM_datasetLab%d_%d', int32(participant), int32(block));
        save(save_filename, 'Ms', 'All_Params', 'All_fits');
    end
end

