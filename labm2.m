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
beta = 25;% softmax noise
alpha = theta(M.thetamapping(1));%learning rate

stick = theta(M.thetamapping(2));% motor perseveration
rho = theta(M.thetamapping(3));% WM weight
epsilon = theta(M.thetamapping(5));%lapse rate
forget = theta(M.thetamapping(4));%WM decay
% model dependent parameters
if M.pfixed(6)
    biasWM = M.fixedvalue(6);% WM learning rate bias
else
    biasWM = theta(M.thetamapping(6));
end
% RL learning rate bias
if M.pfixed(7)
    biasRL = M.fixedvalue(7);
else
    biasRL = theta(M.thetamapping(7));
end
% RL r0 value (r0=1 --> H model)
if M.pfixed(8)
    r0 = M.fixedvalue(8);
else
    r0 = theta(M.thetamapping(8));
end
% policy compression
if length(M.pfixed)<10
    chunk = 0;
elseif M.pfixed(9)
    chunk = M.fixedvalue(9);
else
    chunk = theta(M.thetamapping(9));
end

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
llh = 0;
w_values = [];
set_sizes = [];
%% start the simulation
% loop over blocks
for bl = blocks
    Tb = find(Allblocks == bl);
    % extract experiment information for current block
    stimuli = AllwPat(Tb);
    choices = AllwPat(Tb);
    rewards = AllReward(Tb)/200;
    ns = AllPatch(Tb);
    ns=ns(1);
    Allpatchrew = expe_data(Tb,5:5+ns-1)/200;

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
    lt = log(1/ns);
    llh = llh + lt;
    b=0;
    %loop over trials - 
    for k = 2:length(choices)
        %s = stimuli(k-1);
        
        ctr=90;
        if k==2
            % make first choice same as participants
            choice = choices(k-1)+1;
            R1=choices(k-1)+1;
            [currew, crt]=update(currew,repl,8,0,choice,ctr);
        else
            % make a choice
            choice = select(b);
            R1=choice;
            % store choice
            [currew, crt]=update(currew,repl,8,choices(k-2),choice,ctr);
            choices(k-1) = choice-1;
        end
        % reward is deterministic if choice corresponds to target choice
        r = currew(choice)/200;
        
        % reward is deterministic if choice corresponds to target choice
        % store reward
        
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
        w=(pwmc*w)/((pwmc*w)+(prl*(1-w)));
        %wint=w;
        % model updates
        % WM decay
        for s=1:ns
            WM(1,s) = WM(1,s) + forget*(1/ns - WM(1,s));
        end
        % compute RL/H RPE
        if r==0
            rpe = or(r+1)-(wint*WM(1,choice) + (1-wint)*Q(1,choice));
        else 
            rpe = or(2)-(wint*WM(1,choice) + (1-wint)*Q(1,choice));
        end
        % update RL/H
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
        lt = log(b(AllwPat(k)+1));
        
        % increment
        if ~isnan(lt)
            llh = llh + lt;
            ls(k)=lt;
        end
        
    end

end
llh = -llh;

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
