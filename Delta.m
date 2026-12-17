 

theta = [10; 30]*pi/180;
    omega = [1; 3]*pi/180;

m = [5.0 3.0];  % mass of the links
l = [0.3 0.3];  % lenght of the links
lc = [0.15 0.15];  % center of mass of the links

mest = 1.2*[5.0 3.0];  % mass of the links
lest = 1.1*[0.3 0.3];  % lenght of the links
lcest = [0.15 0.15];  % center of mass of the links

grav =0;

    [M,C,G,b] = pr2l(theta, omega, m, l, lc, grav);
    [Mest,Cest,Gest,best] = pr2l_est(theta, omega, mest, lest, lcest, grav);

    delta = eye(2) - inv(M)*Mest;
    
    norm(delta)