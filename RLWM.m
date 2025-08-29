function llh = RLWM(theta,K, expe_data, M,isrewarding,repl)
% This function performs one simulation of the model, and returns simulated
% data in the same format as experimental data
% input
% theta: vector of parameters (size depends on model M)
% expe_data: experimental data matrix that constrains the experiment on
% which the model is simulated (e.g. sequence of blocks, stimuli, correct
% actions, etc.)
% M: structure containing information about model to be simulated.
%% define model parameters
rng(42);
beta=theta(M.thetamapping(6));
alpha = theta(M.thetamapping(1));%learning rate
stick = theta(M.thetamapping(2));% motor perseveration
rho = theta(M.thetamapping(3));
% rho=0.02% WM weight
epsilon = theta(M.thetamapping(5));%lapse rate
forget = theta(M.thetamapping(4));%WM decay

% model dependent parameters
% if M.pfixed(6)
%     biasWM = M.fixedvalue(6);% WM learning rate bias
% else
%     biasWM = theta(M.thetamapping(6));
% end
% % RL learning rate bias
% if M.pfixed(7)
%     biasRL = M.fixedvalue(7);
% else
%     biasRL = theta(M.thetamapping(7));
% end
% % RL r0 value (r0=1 --> H model)
% if M.pfixed(9)
%     r0 = M.fixedvalue(9);
% else
%     r0 = theta(M.thetamapping(9));
% end
% policy compression
% if length(M.pfixed)<10
%     chunk = 0;
% elseif M.pfixed(9)
%     chunk = M.fixedvalue(9);
% else
%     chunk = theta(M.thetamapping(9));
% end
chunk = 0;
% set up learning rates [alpha- alpha+]
alphaRL = [alpha alpha];
alphaWM = [1 1];
% if M.value==1
%     or = [r0,1];
% else
%     or = [1,1];
% 
% end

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
llh = 0;
w_values = [];
set_sizes = [];
%% start the simulation
% loop over blocks
for bl = blocks
    Tb = find(Allblocks == bl);
    % extract experiment information for current block
    choices = AllwPat(Tb);
    rewards = AllReward(Tb)/200;
    % rewards_raw = AllReward(Tb);
    % rewards = (rewards_raw - mean(rewards_raw)) / (std(rewards_raw) + 1e-6);
    ns = AllPatch(Tb);
    ns=ns(1);
    Allpatchrew = expe_data(Tb,5:5+ns-1)/200;
    % for n = 1:ns
    %     Allpatchrew(:,n) = (Allpatchrew(:,n)-mean(Allpatchrew(:,n)))/(std(Allpatchrew(:,n))+1e-6);
     % end
% for bl = blocks    
%     Tb = find(Allblocks == bl);
% 
%     % Extract experiment information
%     choices = AllwPat(Tb);
%     rewards_raw = AllReward(Tb);
% 
%     % PROPER 0-1 NORMALIZATION (Min-Max Scaling)
%     min_reward = min(rewards_raw);
%     max_reward = max(rewards_raw);
% 
%     % Handle case where all rewards are identical
%     if abs(max_reward - min_reward) < 1e-6
%         rewards = zeros(size(rewards_raw));  % All rewards become 0
%     else
%         rewards = (rewards_raw - min_reward) / (max_reward - min_reward);
%     end
% 
%     % For patch rewards (same principle)
%     ns = AllPatch(Tb);
%     ns = ns(1);
%     Allpatchrew = expe_data(Tb,5:5+ns-1);
% 
%     for n = 1:ns
%         patch_col = Allpatchrew(:,n);
%         col_min = min(patch_col);
%         col_max = max(patch_col);
% 
%         if abs(col_max - col_min) < 1e-6
%             Allpatchrew(:,n) = zeros(size(patch_col));
%         else
%             Allpatchrew(:,n) = (patch_col - col_min) / (col_max - col_min);
%         end
   
    % WM weight
    w = rho*min(1,K/ns);
    w_values = [w_values; w];
    set_sizes = [set_sizes; bl];
    if M.interact
        wint = w;
    else
        wint = 0;
    end
    
    % initialize RL/H weights, and WM weights.
    Q = (1/ns)*ones(nA,ns);
    WM = (1/ns)*ones(nA,ns);
    llh=0;
    lt = log(1/ns);
    llh = llh + lt;
    reward=0;
    %loop over trials - 
    for k = 2:length(choices)
        %s = stimuli(k-1);
        R1 = choices(k-1)+1;
        choice = choices(k-1)+1;
        % reward is deterministic if choice corresponds to target choice
        % store reward
        r = rewards(k-1);
        p = r;
        r = r;
        % x = 0.1;
        % r=r+2*x;
        % if r>1
        %     r=1;
        % end
        
        if r==0
            pwmc=min(1,K/ns)*(1-WM(1,R1))+(1-min(1,K/ns))*1/nA;
        else
            pwmc=min(1,K/ns)*(WM(1,R1))+(1-min(1,K/ns))*1/nA;
        end
        if r==0
            prl=(1-Q(1,R1));
        else
            prl=(Q(1,R1));
        end
        
        % if w>0.99
        %     w=w/2;
        % end
        e = 1e-6;
        w=(pwmc*w)/((pwmc*w)+(prl*(1-w))+e);
        %wint=w;
        % model updates
        % WM decay
        
        for s=1:ns
            WM(1,s) = WM(1,s) + forget*((1/ns) - WM(1,s));
        end
        
        % compute RL/H RPE
        % if r==0
        %     rpe = or(r+1)-(wint*WM(1,choice) + (1-wint)*Q(1,choice));
        % else 
        %     rpe = or(2)-(wint*WM(1,choice) + (1-wint)*Q(1,choice));
        % end
        % update RL/H
        if R1+1 == 9
            Q(1,0) = Q(1,0) + zeta;
            WM(1,0) = WM(1,0) * zeta;
            WM(1, R1 - 1) = WM(1, R1 - 1) + zeta;
            Q(1, R1 - 1) = Q(1, R1- 1) + zeta;
            WM(1, R1 + 1) = WM(1, R1 + 1) + zeta;
            Q(1, R1 + 1) = Q(1, R1 +1) + zeta;
        elseif R1 - 1 == -1
            WM(1,0) = WM(1,8) * zeta;
            Q(1,8) = Q(1,8) * zeta;
            WM(1, R1 - 1) = WM(1, R1 - 1) + zeta;
            Q(1, R1 - 1) = Q(1, R1- 1) + zeta;
            WM(1, R1 + 1) = WM(1, R1 + 1) + zeta;
            Q(1, R1 + 1) = Q(1, R1 +1) + zeta;
        else 
            WM(1, R1 - 1) = WM(1, R1 - 1) + zeta;
            Q(1, R1 - 1) = Q(1, R1- 1) + zeta;
            WM(1, R1 + 1) = WM(1, R1 + 1) + zeta;
            Q(1, R1 + 1) = Q(1, R1 +1) + zeta;
        end
        
        if R1+2 == 9
            Q(1,1) = Q(1,1) + zeta/2;
            WM(1,1) = WM(1,1) * zeta/2;
            WM(1, R1 - 2) = WM(1, R1 - 2) + zeta/2;
            Q(1, R1 -2) = Q(1, R1-2) + zeta/2;
            WM(1, R1 +2) = WM(1, R1 +2) + zeta/2;
            Q(1, R1 + 2) = Q(1, R1 +2) + zeta/2;
        elseif R1 - 2 == -1
            WM(1,0) = WM(1,8) * zeta;
            Q(1,8) = Q(1,8) * zeta;
            WM(1, R1 - 2) = WM(1, R1 -2) + zeta/2;
            Q(1, R1 - 2) = Q(1, R1- 2) + zeta/2;
            WM(1, R1 + 2) = WM(1, R1 + 2) + zeta/2;
            Q(1, R1 + 2) = Q(1, R1 +2) + zeta/2;
        else 
            WM(1, R1 - 2) = WM(1, R1 - 2) + zeta/2;
            Q(1, R1 - 2) = Q(1, R1- 2) + zeta/2;
            WM(1, R1 + 2) = WM(1, R1 +2) + zeta/2;
            Q(1, R1 + 2) = Q(1, R1 +2) + zeta/2;
        end
        if R1+2 == 9
            Q(1,1) = Q(1,1) + zeta/2;
            WM(1,1) = WM(1,1) * zeta/2;
            WM(1, R1 - 2) = WM(1, R1 - 2) + zeta/2;
            Q(1, R1 -2) = Q(1, R1-2) + zeta/2;
            WM(1, R1 +2) = WM(1, R1 +2) + zeta/2;
            Q(1, R1 + 2) = Q(1, R1 +2) + zeta/2;
        elseif R1 - 2 == -1
            WM(1,0) = WM(1,8) * zeta;
            Q(1,8) = Q(1,8) * zeta;
            WM(1, R1 - 2) = WM(1, R1 -2) + zeta/2;
            Q(1, R1 - 2) = Q(1, R1- 2) + zeta/2;
            WM(1, R1 + 2) = WM(1, R1 + 2) + zeta/2;
            Q(1, R1 + 2) = Q(1, R1 +2) + zeta/2;
        else 
            WM(1, R1 - 2) = WM(1, R1 - 2) + zeta/2;
            Q(1, R1 - 2) = Q(1, R1- 2) + zeta/2;
            WM(1, R1 + 2) = WM(1, R1 +2) + zeta/2;
            Q(1, R1 + 2) = Q(1, R1 +2) + zeta/2;
        end
        if R1+3 == 9
            Q(1,2) = Q(1,2) + zeta/4;
            WM(1,2) = WM(1,2) * zeta/4;
            WM(1, R1 - 3) = WM(1, R1 - 3) + zeta/4;
            Q(1, R1 -3) = Q(1, R1-3) + zeta/4;
            WM(1, R1 +3) = WM(1, R1 +3) + zeta/4;
            Q(1, R1 + 3) = Q(1, R1 +3) + zeta/4;
        elseif R1 - 2 == -1
            WM(1,0) = WM(1,8) * zeta;
            Q(1,8) = Q(1,8) * zeta;
            WM(1, R1 - 3) = WM(1, R1 -3) + zeta/4;
            Q(1, R1 - 3) = Q(1, R1- 3) + zeta/4;
            WM(1, R1 + 3) = WM(1, R1 + 3) + zeta/4;
            Q(1, R1 + 3) = Q(1, R1 +3) + zeta/4;
        else 
            WM(1, R1 - 3) = WM(1, R1 - 3) + zeta/4;
            Q(1, R1 - 3) = Q(1, R1- 3) + zeta/4;
            WM(1, R1 + 3) = WM(1, R1 +3) + zeta/4;
            Q(1, R1 + 3) = Q(1, R1 +3) + zeta/4;
        end
        if r==0
            Q(1,choice) = Q(1,choice) + alphaRL(r+1)*(r-Q(1,choice));

        else
            Q(1,choice) = Q(1,choice) + alphaRL(2)*(r-Q(1,choice));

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
        % RL policy with stability
        
        % W_rl = Q(1,:) + stick*side + chunk*bs;
        % W_rl = W_rl - max(W_rl); % subtract max for numerical stability
        % bRL = exp(beta * W_rl);
        % sum_bRL = sum(bRL);
        % if sum_bRL < 1e-8 || any(isnan(bRL))
        %     bRL = ones(1, ns) / ns;  % fallback to uniform policy
        % else
        %     bRL = epsilon/ns + (1-epsilon) * bRL / sum_bRL;
        % end
        % 
        % % WM policy with stability
        % W_wm = WM(1,:) + stick*side + chunk*bs;
        % W_wm = W_wm - max(W_wm);  % subtract max for numerical stability
        % bWM = exp(beta * W_wm);
        % sum_bWM = sum(bWM);
        % if sum_bWM < 1e-8 || any(isnan(bWM))
        %     bWM = ones(1, ns) / ns;  % fallback to uniform policy
        % else
        %     bWM = epsilon/ns + (1-epsilon) * bWM / sum_bWM;
        % end
        % 
        % 
        % 
        % assert(abs(sum(bRL) - 1) < 1e-6, 'bRL does not sum to 1');
        % assert(abs(sum(bWM) - 1) < 1e-6, 'bWM does not sum to 1');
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
        
        % overall policy is the mixture
        b = w*bWM + (1-w)*bRL;
        lt = log(b(AllwPat(k)+1));
        reward = p;
        % increment
        if ~isnan(lt)
            llh = llh + lt;
            ls(k)=lt;
        end
        
    end

end
llh = -llh;

end
