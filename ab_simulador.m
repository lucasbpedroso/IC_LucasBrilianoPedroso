%Cálculo de A e B do sistema para  valores de rho.
clear all

% initialize constants
sim_const;

sim_var;

tau_r_max = 20;

mu1 = [0.2:0.4:1];
mu2 = [0.2:0.4:1];
mu3 = [0.2:0.4:1];

%Pontos de operação
nfases = 4;
i_fase = round(n_pontos/(nfases+1)):round(n_pontos/(nfases+1)):n_pontos-1;

figure;plot(q_d(:,1:n_pontos)')
hold on
plot(i_fase,q_d(:,i_fase)','*')

vmax = 0.1;

n = 2;
ni = 5;

r=1;
for i = 1:nfases
    for j = 1:length(mu1)
        for k=1:length(mu2)
            for p=1:length(mu3)

                [M,C,G,b] = pr2l(q_d(:,i_fase(i)), qd_d(:,i_fase(i)), m, l, lc, grav);

                datax.theta_exo = q_d(:,i_fase(i))';
                datax.dtheta_exo = qd_d(:,i_fase(i))';
                datax.emg = [0 0 0 0 0 0];

                [Tau,K,Sigma] = torquefn(muscles,datax);

                Rho = [Sigma(1)*mu1(j) Sigma(2)*mu2(k) 0;Sigma(3)*mu1(j) Sigma(4)*mu2(k) Sigma(5)*mu3(p)];

                A(:,:,r) = [ zeros(n) eye(n);zeros(n) -inv(M)*C];
                B1(:,:,r) = [ zeros(n); inv(M)];

                B2(:,:,r) = [ zeros(n,ni); inv(M)*tau_r_max inv(M)*Rho];

                     f_1(r) = 1;
                     f_2(r) = q_d(1,i_fase(i));
                     f_3(r) = q_d(2,i_fase(i));
                     f_4(r) = mu1(j);
                     f_5(r) = mu2(k);
                     f_6(r) = mu3(p);

                rho(:,r) = [q_d(1,i_fase(i));
                      q_d(2,i_fase(i));
                     mu1(j);
                     mu2(k);
                     mu3(p)];


                     dfdx_v(:,:,r) = [0  0 0 0 0;
                                      1  0 0 0 0;
                                      0  1 0 0 0;
                                      0  0 1 0 0;
                                      0  0 0 1 0;
                                      0  0 0 0 1];
                r=r+1;

            end
        end
    end
end
np = r-1;

%save AB_com2X.mat  A B2 B1 np rho sigma mu vmax f_1 f_2 dfdx_v

%solve_lpv_com2X



