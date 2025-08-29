function [sim_data, w_values, set_sizes, alpha, reward_history, choice_history, currew_history] = RLWM(theta,expe_data,M,isrewarding,repl)
% This function performs one simulation of the model, and returns simulated
% data in the same format as experimental data
% input
% theta: vector of parameters (size depends on model M)
% expe_data: experimental data matrix that constrains the experiment on
% which the model is simulated (e.g. sequence of blocks, stimuli, correct
% actions, etc.)
% M: structure containing information about model to be simulated.
%% define model parameters 
K = theta(end);% capacity
K
beta = 25;% softmax noise
alpha = theta(M.thetamapping(1));%learning rate
stick = theta(M.thetamapping(2));% motor perseveration
rho = theta(M.thetamapping(3));% WM weight
epsilon = theta(M.thetamapping(4));%lapse rate

% model dependent parameters
if M.pfixed(5)
    biasWM = M.fixedvalue(5);% WM learning rate bias
else
    biasWM = theta(M.thetamapping(5));
end
% RL learning rate bias
if M.pfixed(7)
    biasRL = M.fixedvalue(6);
else
    biasRL = theta(M.thetamapping(6));
end
% RL r0 value (r0=1 --> H model)
if M.pfixed(7)
    r0 = M.fixedvalue(7);
else
    r0 = theta(M.thetamapping(7));
end
% policy compression
if length(M.pfixed)<10
    chunk = 0;
elseif M.pfixed(9)
    chunk = M.fixedvalue(9);
else
    chunk = theta(M.thetamapping(9));
end
chunk=0;
% set up learning rates [alpha- alpha+]
alphaRL = [alpha*biasRL alpha];
alphaWM = [biasWM 1];
if M.value==1
    or = [r0,1];
else
    or = [1,1];

end

%% set up the simulation experiment

% extract relevant experimental data
Allblocks = expe_data(:,3); %currentBlock
AllReward = expe_data(:,4); %reward obtained in action
AllPatch = expe_data(:,15); %total patches
AllwPat = expe_data(:,1); %selected patch

currew = [];%creating array with rewards of patches for simulation

cont = 298.7;
for i = isrewarding
    if i==0
        currew(end+1)=0;
    else 
        currew(end+1)=70;
    end
end
% create new simulation data
sim_data = expe_data;

% identify number of blocks 
blocks = unique(Allblocks)';

% number of actions
nA = 1;

w_values = [];
set_sizes = [];
reward_history = [];
choice_history = [];
currew_history = [];
%% start the simulation
% loop over blocks
for bl = blocks
    
    Tb = find(Allblocks == bl);
    % extract experiment information for current block
    choices = AllwPat(Tb);
    rewards = AllReward(Tb)/200;
    ns = AllPatch(Tb);
    ns=ns(1);
    Allpatchrew = expe_data(Tb,5:5+ns-1)/200;

    % WM weight
    w = rho*min(1,K/ns);
    
    set_sizes = [set_sizes; bl];
    if M.interact
        wint = w;
    else
        wint = 0;
    end
    
    % initialize RL/H weights, and WM weights.
    Q = (1/ns)*ones(nA,ns);
    WM = (1/ns)*ones(nA,ns);
    b= Q(1,:);
    %loop over trials - 
    for k = 2:length(choices)
        cont=cont-1.5;
        %s = stimuli(k-1);
        R1=choices(k-1)+1;
        if k==2
            % make first choice same as participants
            choice = choices(k-1)+1;
        else
            % make a choice
            choice = select(b);
            % store choice
            choices(k-1) = choice-1;
        end
        % reward is deterministic if choice corresponds to target choice
        r = Allpatchrew(k-1,choice);
        
        % store reward
        rewards(k-1) = r;
        s=r*200;
        reward_history = [reward_history; s];
        choice_history = [choice_history; choice-1];
        currew_history = [currew_history; currew];
        if Allpatchrew(k-1,R1)==0
            pwmc=min(1,K/ns)*(1-WM(1,R1))+(1-min(1,K/ns))*1/nA;
        else
            pwmc=min(1,K/ns)*(WM(1,R1))+(1-min(1,K/ns))*1/nA;
        end
        if Allpatchrew(k-1,R1)==0
            prl=(1-Q(1,R1));
        else
            prl=(Q(1,R1));
        end
        w=(pwmc*w)/((pwmc*w)+(prl*(1-w)));
        wint=w;
        w_values = [w_values; w];
        set_sizes = [set_sizes; k];
        % model updates
        % WM decay
        for s=1:ns
            WM(1,s) = WM(1,s) + epsilon*(1/ns - WM(1,s)*Q(1,s));
        end
        % compute RL/H RPE
        if r==0
            rpe = or(r+1)-(wint*WM(1,choice) + (1-wint)*Q(1,choice));
        else 
            rpe = or(2)-(wint*WM(1,choice) + (1-wint)*Q(1,choice));
        end
        % update RL/Ha
        if r==0
            Q(1,choice) = Q(1,choice) + alphaRL(r+1)*rpe;
        else
            Q(1,choice) = Q(1,choice) + alphaRL(2)*rpe;
        end
        %update WM
        if r==0
            WM(1,choice) = WM(1,choice) + alphaWM(r+1)*(r-WM(1,choice));
        else
            WM(1,choice) = WM(1,choice) + alphaWM(2)*(r-WM(1,choice));
        end
        % set up sticky choice
        side=zeros(1,ns);
        side(choice)=1;
        
        % compute policy compression
        if chunk>0
            for s=1:ns
                W = Q(1,choice)+stick*side;
                bRLs(1,:) = exp(beta*W);
                bRLs(1,:) = epsilon/ns + (1-epsilon)*bRLs(1,:)/sum(bRLs(1,:));
                W = WM(1,choice)+stick*side;
                bWMs(1,:) = exp(beta*W);
                bWMs(1,:) = epsilon/ns + (1-epsilon)*bWMs(1,:)/sum(bWMs(1,:));
            end
            bs = w*mean(bWMs) + (1-w)*mean(bRLs);
        else
        bs=0;
        end
        
        % set up RL policy with sticky and compression
        W = Q(1,:)+stick*side+chunk*bs;
        bRL = exp(beta*W);
        % include random lapses
        bRL = epsilon/ns + (1-epsilon)*bRL/sum(bRL);
        % set up WM policy with sticky and compression
        W = WM(1,:)+stick*side+chunk*bs;
        bWM = exp(beta*W);
        % include random lapses
        bWM = epsilon/ns + (1-epsilon)*bWM/sum(bWM);
        % overall policy is the mixture
        b = w*bWM + (1-w)*bRL;
    end
    % store rewards and choices for this block
    Allrewards(Tb) = rewards*200;
    Allchoices(Tb) = choices;
    sim_data(Tb,4)=rewards*200;
    sim_data(Tb,1)=choices;

end
end

function a = select(pr)
    % Implement random choice selection based on a probability distribution
    a = find([0 cumsum(pr)] < rand, 1, 'last');
end
function [cu,cont] = update(currew,repl,patches,prev,curr,control)
    cu = currew;
    cont = control;
    i=1;
    if repl(curr) ~= 0
        for r = repl
            if r==0
                i=i;
            elseif r~=0 && i~=curr
                if (cu(i)+r)<=200
                    cu(i)=cu(i)+r;
                end
                
            elseif r~=0 && i==curr
                cu(i) = 0.9*cu(i);
                cu(i) = floor(cu(i));
                
            end
            i=i+1;
        end
    end
    if patches == 8
        if (abs(curr-prev) == 1 || abs(curr-prev) == 7)
            cont = cont - 1;
        elseif (abs(curr-prev) == 2 || abs(curr-prev) == 6)
            cont = cont - 1.847;   
        elseif (abs(curr-prev) == 3 || abs(curr-prev) == 5)
            cont = cont - 2.415;
        elseif (abs(curr-prev) == 4)
            cont = cont - 2.612;
        
        end
    else 
        if (abs(curr-prev) == 1 || abs(curr-prev) == 9)
            cont = cont - 1;
        elseif (abs(curr-prev) == 2 || abs(curr-prev) == 8)
            cont = cont - 1.902;   
        elseif (abs(curr-prev) == 3 || abs(curr-prev) == 7)
            cont = cont - 2.618;
        elseif (abs(curr-prev) == 4 || abs(curr-prev) == 6)
            cont = cont - 3.078;
        elseif (abs(curr-prev) == 5)
            cont = cont - 3.236;
        end
    end
end

runGenRec = true; % Set to true to re-run the generate and recover (SLOW)
if runGenRec
    clear all;
    
    % Parameters
    gen_m = 1;
    n_sims = 3; % Number of simulations to average over
    participants = 1:6;
    blocks = 1:5;
    colors = lines(length(participants)); % Colors for participants
    
    % Initialize storage
    all_w_by_block = cell(length(blocks), 1); % WM contributions per block
    reward_diff_matrix = zeros(length(participants), length(blocks)); % Reward differences
    alpha_matrix = zeros(length(participants), length(blocks)); % Alpha values
    actual_rewards_all = cell(length(participants), length(blocks)); % Store actual rewards
    simulated_rewards_all = cell(length(participants), length(blocks)); % Store simulated rewards
    
    for b = 2:2%length(blocks)
        all_w_by_block{b} = cell(length(participants), 1);
    end
    
    % Process each participant and block
    for p_idx = 1:length(participants)
        p = participants(p_idx);
        
        for b_idx = 2:2%length(blocks)
            b = blocks(b_idx);
            
            % Load dataset
            dataset_file = sprintf('lab%d_%d.xlsx', p, b);
            try
                X = readmatrix(dataset_file);
            catch
                error('Dataset not found: %s', dataset_file);
            end
            
            % Load fit results
            fit_file = sprintf('FitRLWM_datasetLab%d_%d.mat', p, b);
            try
                load(fit_file, 'All_Params', 'Ms');
            catch
                error('Fit file not found: %s', fit_file);
            end
            
            % Get generative parameters
            gen_params = All_Params{gen_m};
            
            % Initialize temporary storage for simulations
            w_sims = cell(n_sims, 1);
            reward_diffs = zeros(n_sims, 1);
            alpha_sims = zeros(n_sims, 1);
            actual_rewards_trials = X(:,4); % Actual rewards for each trial
            simulated_rewards_trials = zeros(size(X,1), n_sims); % Simulated rewards for each trial
            
            % Run simulations
            for sim = 1:n_sims
                isrewarding = [1,0,0,1,1,0,1,0];
                repl = [2,0,0,4,8,0,16,0];
                [sim_data, w, set_sizes, alpha, reward_history, choice_history, currew_history] = RLWM(gen_params(1,:), X, Ms{gen_m},isrewarding,repl);
                
                % Calculate reward difference for this simulation
                data_table = table(reward_history, choice_history, currew_history, 'VariableNames', {'Reward', 'Choice', 'Currew'});

                % Save the table to a CSV file
                csv_filename = sprintf('Participant_%d_Block_%d_results.csv', p, b);
                writetable(data_table, csv_filename);

                actual_rewards = sum(X(:,4)); % Assuming rewards in column 4
                simulated_rewards = sum(sim_data(:,4));
                reward_diffs(sim) = simulated_rewards - actual_rewards;
                
                % Store WM contributions, alpha, and simulated rewards for this simulation
                w_sims{sim} = w;
                alpha_sims(sim) = alpha;
                simulated_rewards_trials(:, sim) = sim_data(:,4); % Store simulated rewards per trial
            end
            
            % Average WM contributions across simulations
            %avg_w = mean(cat(3, w_sims{:}), 3); % Average along the 3rd dimension
            %all_w_by_block{b_idx}{p_idx} = avg_w;
            
            % Average reward differences and alpha across simulations
            reward_diff_matrix(p_idx, b_idx) = mean(reward_diffs);
            alpha_matrix(p_idx, b_idx) = mean(alpha_sims);
            
            % Store actual and simulated rewards for this participant and block
            actual_rewards_all{p_idx, b_idx} = actual_rewards_trials;
            simulated_rewards_all{p_idx, b_idx} = mean(simulated_rewards_trials, 2); % Average across simulations
            experimental_choices = X(:, 1); % Assuming choices are in the first column

            % Plot simulated and experimental choices
            
            figure;
            hold on;
            plot(choice_history, 'o-', 'LineWidth', 1.5, 'MarkerSize', 8, 'DisplayName', 'Simulated Choices');
            plot(experimental_choices, 'x-', 'LineWidth', 1.5, 'MarkerSize', 8, 'DisplayName', 'Experimental Choices');
            title(sprintf('Choices vs Trials - Participant %d, Block %d', p, b));
            xlabel('Trial Number');
            ylabel('Choice');
            ylim([0, max([choice_history; experimental_choices]) + 1]); % Adjust y-axis limits
            legend('show');
            grid on;
            hold off;
        end
    end
    
    % Plot actual vs simulated rewards per trial for each participant and block
    % for p_idx = 1:length(participants)
    %     for b_idx = 2:2%length(blocks)
    %         p=p_idx;
    %         b=b_idx;
    %         figure;
    %         hold on;
    %         title(sprintf('Actual vs Simulated Rewards - Participant %d, Block %d', participants(p_idx), blocks(b_idx)));
    %         xlabel('Trial Number');
    %         ylabel('Reward');
    % 
    %         % Plot actual rewards
    %         plot(actual_rewards_all{p_idx, b_idx}, 'b', 'LineWidth', 1.5, 'DisplayName', 'Actual Rewards');
    % 
    %         % Plot simulated rewards
    %         plot(simulated_rewards_all{p_idx, b_idx}, 'r', 'LineWidth', 1.5, 'DisplayName', 'Simulated Rewards');
    % 
    %         legend('show');
    %         grid on;
    %         hold off;
    % 
    %     end
    % end
    
    % Plot reward differences
    figure;
    hold on;
    title('Actual - Simulated Reward Difference by Block');
    xlabel('Block Number');
    ylabel('Reward Difference');
    
    for p_idx = 1:length(participants)
        plot(blocks, reward_diff_matrix(p_idx,:), 'Color', colors(p_idx,:), ...
            'Marker', 'o', 'LineStyle', '-', 'LineWidth', 1.5, ...
            'DisplayName', sprintf('Participant %d', participants(p_idx)));
    end
    legend('show');
    grid on;
    hold off;
    
    % Plot alpha values
    figure;
    hold on;
    title('Alpha Values by Block');
    xlabel('Block Number');
    ylabel('Alpha');
    
    for p_idx = 1:length(participants)
        plot(blocks, alpha_matrix(p_idx,:), 'Color', colors(p_idx,:), ...
            'Marker', 'o', 'LineStyle', '-', 'LineWidth', 1.5, ...
            'DisplayName', sprintf('Participant %d', participants(p_idx)));
    end
    legend('show');
    grid on;
    hold off;
    
    % Plot histograms of reward differences for each block
    bin_edges = -6000:1000:6000; % Define bin edges for the histogram
    for b_idx = 2:2%length(blocks)
        figure;
        hold on;
        title(sprintf('Reward Difference Distribution - Block %d', blocks(b_idx)));
        xlabel('Reward Difference');
        ylabel('Number of Participant-Block Pairs');
        
        % Extract reward differences for this block
        reward_diffs_block = reward_diff_matrix(:, b_idx);
        
        % Plot histogram
        histogram(reward_diffs_block, bin_edges, 'FaceColor', [0.5 0.5 0.5], 'EdgeColor', 'k');
        
        % Add vertical line at zero for reference
        xline(0, 'r--', 'LineWidth', 1.5);
        
        grid on;
        hold off;
    end
end