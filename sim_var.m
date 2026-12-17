% Simulation environment of a 2-link planar manipulator
% Copyright 2011 Adriano Siqueira
% File sim_var.m
% Define variables used by all controllers

more off;
disp('Initializing variables, please wait...');
disp(' ');

sim_time = 0;  % simulated time
time_clock = 0;  % wall-clock time
counter = 0;  % generic counter
stat = zeros(n,1);  % statistics collected
time = 0:dt:(tfinal-dt);  % time vector
i=1;
grav = ((1+grav_flag)/2)*9.81;

S = zeros(1,max_sample); 
i_dist = zeros(1,max_sample); 
i_high = zeros(n,max_sample); 
i_low = zeros(n,max_sample); 
i_zero = zeros(n,max_sample); 

mest = m*du(1);  % estimated masses of the links
lest = l*du(2);  % estimated lenghts of the links
lcest = lc*du(3);  % estimated center of masses of the links

q_d = zeros(n,max_sample);  % desired joint angles
qd_d = zeros(n,max_sample);  % desired joint velocities
qdd_d = zeros(n,max_sample);   % desired joint accelerations
q = zeros(n,max_sample);  % actual joint angles
qd = zeros(n,max_sample);  % actual joint velocities
qdd = zeros(n,max_sample);  % actual joint accelerations
qdd_c = zeros(n,max_sample);  % computed value of qdd
qd_r = zeros(n,max_sample);  % desired joint velocities
qdd_r = zeros(n,max_sample);   % desired joint accelerations
eq = zeros(n,max_sample);  %position error
eqd = zeros(n,max_sample);  %velocity error
theta = init_cond;  % current value of q
omega = zeros(n,1);  % current value of qd
errorq = zeros(n,1);  % position error
errorqd = zeros(n,1);  % velocity error
soma=zeros(n,1);
Theta = zeros(2,max_sample);  %position error
Thetad = zeros(2,max_sample);  %position error
x_d = zeros(n,max_sample);
xd_d = zeros(n,max_sample);
xdd_d = zeros(n,max_sample);
x = zeros(1,max_sample);
y = zeros(1,max_sample);
xd = zeros(n,max_sample);
xdd = zeros(n,max_sample);
incerteza = zeros(n,max_sample);
incerteza_tau = zeros(n,max_sample);
determ = zeros(1,max_sample);
f = zeros(n,max_sample);
f_est = zeros(n,max_sample);
f_est2 = zeros(n,max_sample);
p = zeros(n,max_sample);
p_est = zeros(n,max_sample);
p_est2 = zeros(n,max_sample);
dp_est = zeros(n,max_sample);
r = zeros(n,max_sample);
lambda = zeros(n,max_sample);
lambda_est = zeros(n,max_sample);
lambda_est2 = zeros(n,max_sample);
f_atr = zeros(n,max_sample);

x_est = zeros(2*n,max_sample);


Af = 0;
Ac = [0 0 1 0;...
      0 0 0 1;...
      0 0 Af 0; ...
      0 0 0 Af]; 
Bc = [1 0;0 1;0 0;0 0];

Ak = eye(4) + Ac*dt;
Bk = Bc*dt;

Q = diag([10 10 10000 10000],0);
R = diag([1e-4 1e-4],0);

P = eye(4); 
P = Ak*P*Ak'+ Q;

H = [1 0 0 0; 0 1 0 0]*dt;
K_FK = [100 0; ...
          0 100; ...
       1000 0; ...
          0 1000]; 


errorq_ant = [0;0];
tau_ant = [0;0];

tau = zeros(n,max_sample);  % torque applied to the joints
tau_c = zeros(n,max_sample);  
tau_sup = zeros(n,max_sample);  
tau_til = zeros(n,max_sample); 
tau_m = zeros(n,max_sample);  % torque from muscles
K_m = zeros(n,max_sample);  % torque from muscles
sigma_m = zeros(5,max_sample);  % torque from muscles

d_center = zeros(n,max_sample); 

torque = zeros(n,1);  % current value of tau
u = zeros(n,max_sample);  % control input

Tau = [0;0];
K = [0;0];
Sigma = [0;0];

pert = zeros(n,max_sample);  % disturbance applied to the joints

tsalto = [1 1];
amp = [.3 -.1];
dp = [.2 .2];
freq = [5.8 6.3];

reach1 = zeros(n,1);  % set-point reaching flag
reach = zeros(n,1);  % set-point reaching flag
count_reach1 = 0;  % number of active joints that converged
count_reach = 0;  % number of active joints that converged

M = zeros(n,n);  % inertia tensor matrix
b = zeros(n,1);  % non-inertial and gravitational torques
Mest = zeros(n,n);  % estimated inertia tensor matrix
best = zeros(n,1);  % estimated non-inertial and gravitational torques
C = zeros(n,n);
Cest = zeros(n,n);
G = zeros(n,1);  %gravitational torques
Gest = zeros(n,1);% estimated gravitational torques
[M,C,G,b] = pr2l(theta, omega, m, l, lc, grav);
[Mest,Cest,Gest,best] = pr2l_est(theta, omega,  mest, lest, lcest, grav);
W = inv(M);

velocity_f=[0;0];

% Condição Inicial e Trajetória desejada

[a_quadril,a_joelho,av_quadril,av_joelho,tempo_max,a_tau_til] = sim_traj_walking;

% ===== EXP003: referencia q_d periodica por serie de Fourier (K = 10, minimos quadrados) =====
% ORIGINAL: q_d avaliada pelos polinomios de ordem 15 a_quadril e a_joelho.
% Alteracao: so a funcao que gera q_d (e a condicao inicial, que fica sobre ela).
% tau_til, qd_d e todos os parametros continuam como no EXP001.
K_fourier = 10;
[c_quadril, c_joelho, w0_fourier] = sim_traj_fourier(K_fourier);
ref_quadril = @(tt) fourier_val(c_quadril, w0_fourier, tt);
ref_joelho  = @(tt) fourier_val(c_joelho,  w0_fourier, tt);
% =============================================================================================

% 
% for j = 1:max_sample,
%     q(:,j) = init_cond;
% end;
% q_d(:,1)=init_cond;

% ORIGINAL: q(:,1) = [polyval(a_quadril,0); -polyval(a_joelho,0)] - [pi/2;0];
q(:,1) = [ref_quadril(0); -ref_joelho(0)] - [pi/2;0];   % EXP003
qd(:,1) = [0;0];%[polyval(av_quadril,0); -polyval(av_joelho,0)];

n_iterations = 0;
tempo_ajuste = 4; %multiplicação do tempo do passo
n_pontos = round((tempo_max*tempo_ajuste)/dt); %1475 para tempo_ajuste = 4
n_pontos_box = 100;
w_db = [0.05;0.02];
k_sup = 10;

for k=1:max_sample,
          T = time(k) - n_iterations*tempo_max*tempo_ajuste;
          if T > tempo_max*tempo_ajuste;
              n_iterations = n_iterations+1;
          end
          % ORIGINAL:q_d(:,k) = [polyval(a_quadril,T/tempo_ajuste); -polyval(a_joelho,T/tempo_ajuste)] - [pi/2;0];
          q_d(:,k) = [ref_quadril(T/tempo_ajuste); -ref_joelho(T/tempo_ajuste)] - [pi/2;0];   % EXP003
          qd_d(:,k) = [polyval(av_quadril,T/tempo_ajuste); -polyval(av_joelho,T/tempo_ajuste)];

          tau_til(:,k) = [polyval(a_tau_til(1,:),T/tempo_ajuste); -polyval(a_tau_til(2,:),T/tempo_ajuste)];
end

n_passos = 0;


% if (all(cont =='CTq')|all(cont =='PID')|all(cont =='ADP')|all(cont =='CEV')|all(cont =='HIN')|all(cont =='LPV')),
% 
%     if traj == 1,
%         %Estabelece 5 segundos para intervalos de 30 graus
%         time_inicial = time(i);
%         time_final = time(i) + (abs(set_point-init_cond)/0.3491)*2;
%         qif =[q_d(:,i)'; qd_d(:,i)'; qdd_d(:,i)'; set_point';zeros(1,n); zeros(1,n)];
%         for j=1:n
%             [a_aaa(:,j)] = ctraj(time_inicial,time_final(j),qif(:,j));
%         end;
%         for k=1:max_sample,
%             T = time(k);
%             for j = 1:n
%                 if T < time_final(j),
%                     [q_d(j,k), qd_d(j,k), qdd_d(j,k)]=vtraj(T,a_aaa(:,j));
%                 else
%                     q_d(j,k)=set_point(j);
%                     qd_d(j,k)=0;
%                     qdd_d(j,k)=0;
%                 end;
%             end
% 
% 
%         end;
% 
%     elseif traj == 2,
%         qd0 = zeros(n,1);
%         qd1 = qd0;
%         tb = [0.8;0.5];
%         vmax = [5;10]*pi/180;
%         [q_d,qd_d,qdd_d] = jtraj_lpb(init_cond,set_point,time,vmax,tb,qd0,qd1);
% 
%     elseif traj == 3,
%         %seno
%         for k=1:max_sample,
%             T = time(k);
%             q_d(:,k) = (30*pi/180)*sin(pi*time(k)/5)+(20*pi/180)*cos(pi*time(k)/3);
%             qd_d(:,k) = pi*(30*pi/180)*cos(pi*time(k)/5)/5 -pi*(20*pi/180)*sin(pi*time(k)/3)/3;
%             qdd_d(:,k) =-pi*pi*(30*pi/180)*sin(pi*time(k)/5)/25-pi*pi*(20*pi/180)*cos(pi*time(k)/3)/9;
%         end
% 
%     elseif traj == 4,
%         % Degrau
%         for k=1:max_sample,
%             q_d(:,k)=set_point;
%             qd_d(:,k)=[0;0];
%             qdd_d(:,k)=[0;0];
%         end
% 
%     end
% 
% elseif all(cont =='Car')
%     [xy_init_cond] = sim_forw_kin(init_cond,l);
%     [xy_set_point] = sim_forw_kin(set_point,l);
% 
%     time_inicial = time(i);
%     time_final = time(i) + max((abs(xy_set_point-xy_init_cond)/0.4)*5)*[1;1];
%     qif =[xy_init_cond'; zeros(1,n); zeros(1,n); xy_set_point';zeros(1,n); zeros(1,n)];
%     for j=1:n
%         [a_aaa(:,j)]=ctraj(time_inicial,time_final(j),qif(:,j));
%     end;
%     for k=1:max_sample,
%         T = time(k);
%         for j = 1:n
%             if T < time_final(j),
%                 [x_d(j,k), xd_d(j,k), xdd_d(j,k)]=vtraj(T,a_aaa(:,j));
%             else
%                 x_d(j,k)=xy_set_point(j);
%                 xd_d(j,k)=0;
%                 xdd_d(j,k)=0;
%             end;
%         end;
%     end;
% 
% end


