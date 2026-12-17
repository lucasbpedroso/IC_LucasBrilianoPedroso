% Simulation environment of a 2-link planar manipulator
% Copyright 2011 Adriano Siqueira
% File sim_loop.m
% Implements the control loop

clc;
tic
%more on;

disp(['Computing till t = ', num2str(tfinal), ' s, please wait...']);
disp(' ');

% ===== EXP001: janela movel simetrica (Duschau-Wicke et al., 2010, Eqs. 13-14) =====
% Meia-largura da janela em amostras (w_window do artigo). Mantem o tamanho total
% da janela original (n_pontos_box = 100 amostras): 50 para tras + 50 para frente.
w_janela = round(n_pontos_box/2);         % 50 amostras = 0,15 s = 3,39 % do ciclo
desloc_janela = -w_janela:w_janela;        % deslocamentos em torno da referencia temporal
i_ref = zeros(1,max_sample);               % indice (1..n_pontos) da referencia escolhida no ciclo
% ===================================================================================

for i = 1:max_sample


    T = time(i) - n_passos*tempo_max*tempo_ajuste;
    S(i) = T/(tempo_max*tempo_ajuste);
    if T > tempo_max*tempo_ajuste
         n_passos = n_passos+1;
    end

    % --- EXP001: janela simetrica com indices circulares (mod 1 das Eqs. 13-14) ---
    % ORIGINAL:
    % q_box = q_d(:,(i-n_passos*n_pontos):(i-n_passos*n_pontos+n_pontos_box));
    % tau_til_box = tau_til(:,(i-n_passos*n_pontos):(i-n_passos*n_pontos+n_pontos_box));
    k_t = i - n_passos*n_pontos;                           % referencia temporal (S_t), como no original
    idx_box = mod(k_t - 1 + desloc_janela, n_pontos) + 1;  % de k_t-w a k_t+w, sempre em 1..n_pontos

    q_box = q_d(:,idx_box);

    tau_til_box = tau_til(:,idx_box);

    d = pdist2(q_box',theta');
    i_dist(i) = find(d == min(d));        % posicao na janela (w_janela+1 = referencia temporal)
    i_ref(i) = idx_box(i_dist(i));        % indice da referencia escolhida dentro do ciclo

    errorq = q_box(:,i_dist(i)) - theta;
    %errorq = q_d(:,i_dist(i)) - theta;
    %errorqd = qd_d(:,i_dist(i)) - omega;

    %errorq = q_d(:,i) - theta;
    %errorqd = qd_d(:,i) - omega;
    errorqd = - omega;

    delta_error = norm(errorq);

    for j =1:n,
        if errorq(j) > 0.5*w_db(j)
            errorq(j) = errorq(j) - 0.5*w_db(j);
            i_high(j,i) = i;
        elseif errorq(j) < -0.5*w_db(j)
            errorq(j) = errorq(j) + 0.5*w_db(j);
            i_low(j,i) = i;
        else
            errorq(j) = 0;
            i_zero(j,i) = i;
        end
    end

    delta_error_til = norm(errorq);

    d_center(i) = (delta_error -delta_error_til)/norm(w_db);

    tau_sup(:,i) = tau_til_box(:,i_dist(i))*(1-d_center(i))*k_sup;

    soma = soma + (errorq*dt);

    eq(:,i)=errorq;
    eqd(:,i)=errorqd;
    som(:,i)=soma;

    errorq_f = set_point-theta;
    errorqd_f = velocity_f-omega;


%     % verify if active joints reached set-point
%     for j = 1:n,
%         if ((reach1(j) == 0) & ...
%                 (abs(errorq_f(j)) < max_error(1)) & ...
%                 (abs(errorqd_f(j)) < max_error(2))),
%             reach1(j) = 1;
%             count_reach1 = count_reach1 + 1;
%             stat(j) = i*dt;
%             set(motor(j),'Color',act_reach_color);
%         end;
%     end;


    if all(cont =='PID')
        kp = [50 0; 0 30];
        kv = [5 0; 0 2];
        
        if ki_flag == 1
            ki = 0.3*[1 0;0 1];
        elseif ki_flag == -1
            ki = 0*[1 0;0 1];
        end

        % control law
        if grav_comp_flag == -1,
            tau_c(:,i) = kp*errorq + kv*errorqd + ki*soma;
           
        elseif grav_comp_flag == 1,
            tau_c(:,i) = kp*errorq + kv*errorqd + ki*soma + Gest;
        end


        datax.theta_exo = theta';
        datax.dtheta_exo = omega';
        datax.emg = [0 0 0 0 0 0];

        [Tau,K,Sigma] = torquefn(muscles,datax);

        tau_m(:,i) = Tau;
        K_m(:,i) = K;
        sigma_m(:,i) = Sigma;


        tau(:,i) = tau_c(:,i) + tau_sup(:,i) + tau_m(:,i);


    end

    % Disturbances
    if dist_flag == 1

        for j=1:2,
            pert(j,i) = (amp(j)*exp(-((time(i)-tsalto(j))^2)/(2*dp(j)^2))*sin(freq(j)*pi*time(i)))';
        end

    end

    tau(:,i) = tau(:,i) + pert(:,i);

    if tor_flag == -1,
        tau(:,i) = [0;0];
    end

    for j=1:2,
        if tau(j,i)>tau_sat,
            tau(j,i)=tau_sat;
        end;
        if tau(j,i)<-tau_sat,
            tau(j,i)=-tau_sat;
        end;
    end;

%     tau(1,i) = 0;
%     tau(2,i) = .01;

    torque = tau(:,i);

    J = sim_jacob(theta,l);
    [x(i),y(i)] = sim_forw_kin(theta,l);
    f(:,i) = [0;0];
    
    % invert dynamic model using Newton-Euler method
    W = inv(M);
    qdd(:,i+1) = W*(torque - C*omega - G + J'*f(:,i) - f_atr(:,i));
    qd(:,i+1) = qd(:,i) + qdd(:,i+1)*dt;
    q(:,i+1) = q(:,i) + qd(:,i+1)*dt + 0.5*qdd(:,i+1)*dt*dt;


    % correct q so that angles remain between -pi and pi
    index = find(q(1:2,i) < -pi);
    if (~isempty(index))
        q(index,i) = q(index,i) + 2*pi;
    end;
    index = find(q(1:2,i) > pi);
    if (~isempty(index))
        q(index,i) = q(index,i) - 2*pi;
    end;


    % update theta and omega
    theta = q(:,i);
    omega = qd(:,i);

    [M,C,G,b] = pr2l(theta, omega, m, l, lc, grav);
    [Mest,Cest,Gest,best] = pr2l_est(theta, omega, mest, lest, lcest, grav);


    % exit upon user's request
    if (terminate)
        break;
    end;
    time_clock = time_clock + dt;

    % exit after a while if control is finished
    if (count_reach1 == n),
        counter = counter + 1;
        if (counter >= run_after_done),
            break;
        end;
    end;

    % movie generation

    if (rem(i,graphic_step) == 0),
        % compute sum of joint angles
        for j = 1:2,
            phi(j) = sum(theta(1:j));
        end;
        cphi = cos(phi);
        sphi = sin(phi);
        % run forward kinematic to find out where joints are
        X(1) = 0;
        Y(1) = 0;
        for j = 2:2+1,
            X(j) = X(j-1) + l(j-1)*cphi(j-1);
            Y(j) = Y(j-1) + l(j-1)*sphi(j-1);
        end;
        % display the robot
        for j = 1:2+1,
            set(motor(j),'XData',X(j),'YData',Y(j));
        end;

        set(link,'XData',X,'YData',Y);
    end;
    if (rem(i,graphic_step) == 0),
        % adjust time


        set(time_value,'String',num2str(time_clock));

        drawnow;
    end;


end;

% calculation of time spent on loop
sim_time = toc;
disp(['Time spent on each control loop = ', ...
    num2str(sim_time/i), ' s']);
disp(['Total time spent on simulation  = ', num2str(sim_time), ' s']);
disp(' ');

% throw away unused portions of vectors
time = time(1:i-1);
tau = tau(:,1:i-1);
tau_c = tau_c(:,1:i-1);
tau_sup = tau_sup(:,1:i-1);
tau_til = tau_til(:,1:i-1);
pert = pert(:,1:i-1);
u = u(:,1:i-1);
q = q(:,1:i-1);
qd = qd(:,1:i-1);
qdd = qdd(:,1:i-1);
q_d = q_d(:,1:i-1);
qd_d = qd_d(:,1:i-1);
qdd_d = qdd_d(:,1:i-1);
qdd_c = qdd_c(:,1:i-1);
eq=eq(:,1:i-1);
som=som(:,1:i-1);
eqd=eqd(:,1:i-1);
x_d = x_d(:,1:i-1);
xd_d = xd_d(:,1:i-1);
xdd_d = xdd_d(:,1:i-1);
x = x(:,1:i-1);
y = y(:,1:i-1);
xd = xd(:,1:i-1);
xdd = xdd(:,1:i-1);
Theta=Theta(:,1:i-1);
Thetad=Thetad(:,1:i-1);
incerteza = incerteza(:,1:i-1);
f = f(:,1:i-1);
f_est = f_est(:,1:i-1);
f_est2 = f_est2(:,1:i-1);
p = p(:,1:i-1);
p_est = p_est(:,1:i-1);
p_est2 = p_est2(:,1:i-1);
dp_est = dp_est(:,1:i-1);
lambda = lambda(:,1:i-1);
lambda_est = lambda_est(:,1:i-1);
lambda_est2 = lambda_est2(:,1:i-1);
f_atr = f_atr(:,1:i-1);
i_dist = i_dist(1:i-1);
i_ref = i_ref(1:i-1);                   % EXP001
i_high = i_high(:,1:i-1);
i_low = i_low(:,1:i-1);
i_zero = i_zero(:,1:i-1);

x_est = x_est(:,1:i-1);

qdd_r = qdd_r(:,1:i-1);
qd_r = qd_r(:,1:i-1);
r = r(:,1:i-1);
determ =  determ(:,1:i-1);
%f2 = f2(:,1:i-1);

tau_m = tau_m(:,1:i-1);
K_m = K_m(:,1:i-1);
sigma_m = sigma_m(:,1:i-1);

S = S(1:i-1);
d_center = d_center(1:i-1);

% figure;plot(time,p,'b',time,p_est,'k',time,p_est2,'m')
% figure;plot(time,lambda,'b',time,lambda_est,'k',time,lambda_est2,'m')
% figure;plot(time,f,'b',time,f_est,'k',time,f_est2,'m')


more off;

time_FT = time;
eval(['q_S_',cont,' = q;']);
eval(['qd_S_',cont,' = qd;']);
eval(['q_dS_',cont,' = q_d;']);
eval(['qd_dS_',cont,' = qd_d;']);
eval(['tau_S_',cont,' = tau;']);
eval(['time_S_',cont,' = time;']);


%generation of the graphics
sim_graph;
%if all(cont =='ADP'),
%    sim_graph_adp;
%end

set(0,'Current',graph_interface);


if (terminate == 1)
    terminate =0;
end;

disp(sprintf('\a')); % bell
disp(sprintf('\a')); % bell

% final touch
more off;
drawnow

