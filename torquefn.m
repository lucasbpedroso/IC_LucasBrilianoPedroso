function [Tau,K,Sigma] = torquefn(muscles,datax)

emg = datax.emg;
theta_exo = datax.theta_exo*180/pi + [90 0];

dtheta_exo = 0;%mean(datax.dtheta_exo);

emg1_f3 = emg(1);
emg2_f3 = emg(2);
emg3_f3 = emg(3);
emg4_f3 = emg(4);
emg5_f3 = emg(5);
emg6_f3 = emg(6);

MVC = muscles.MVC;

param = muscles.param;
paramK = muscles.paramK;

%Ativação
A1  = param(1);
a1 = (exp(A1*emg1_f3*MVC(1)^(-1)) -1 )/(exp(A1) -1 );

A2  = param(2);
a2 = (exp(A2*emg2_f3*MVC(2)^(-1)) -1 )/(exp(A2) -1 );

A3  = param(3);
a3 = (exp(A3*emg3_f3*MVC(3)^(-1)) -1 )/(exp(A3) -1 );

A4  = param(4);
a4 = (exp(A4*emg4_f3*MVC(4)^(-1)) -1 )/(exp(A4) -1 );

A5  = param(5);
a5 = (exp(A5*emg5_f3*MVC(5)^(-1)) -1 )/(exp(A5) -1 );

A6  = param(6);
a6 = (exp(A6*emg6_f3*MVC(6)^(-1)) -1 )/(exp(A6) -1 );

% % % % % % %vast_intermedius
% % % % % % a6 = (a2 + a3)/2;

% ativacao = 1;
% a1 = ativacao*ones(length(theta_exo),1)';
% a2 = ativacao*ones(length(theta_exo),1)';
% a3 = ativacao*ones(length(theta_exo),1)';
% a4 = ativacao*ones(length(theta_exo),1)';
% a5 = ativacao*ones(length(theta_exo),1)';
% a6 = ativacao*ones(length(theta_exo),1)';


%figure;plot(a1);hold on;plot(a2,'r');plot(a3,'g');plot(a4,'k');plot(a5,'c');plot(a6,'m');


% RECTUS FEMORIS


RF_actFibForce = polyvaln(muscles.p_RF_actFibForce,theta_exo);
RF_pasFibForce = polyvaln(muscles.p_RF_pasFibForce,theta_exo);
RF_momArm_knee = polyvaln(muscles.p_RF_momArm_knee,theta_exo);
%RF_momArm_deri = polyval(muscles.p_RF_momArm_deri,theta_exo);
RF_musTenLength = polyvaln(muscles.p_RF_musTenLength,theta_exo);
RF_normFlength = polyvaln(muscles.p_RF_normFlength,theta_exo);
RF_phi = asin(sin(muscles.RF_phi0)./RF_normFlength);
RF_ForceVel = polyval(muscles.p_RF_ForceVel,dtheta_exo) - (polyval(muscles.p_RF_ForceVel,0)-1);

RF_momArm_hip = polyvaln(muscles.p_RF_momArm_hip,theta_exo);

% VASTUS MEDIALIS


VM_actFibForce = polyvaln(muscles.p_VM_actFibForce,theta_exo);
VM_pasFibForce = polyvaln(muscles.p_VM_pasFibForce,theta_exo);
VM_momArm_knee = polyvaln(muscles.p_VM_momArm_knee,theta_exo);
%VM_momArm_deri = polyval(muscles.p_VM_momArm_deri,theta_exo);
VM_musTenLength = polyvaln(muscles.p_VM_musTenLength,theta_exo);
VM_normFlength = polyvaln(muscles.p_VM_normFlength,theta_exo);
VM_phi = asin(sin(muscles.VM_phi0)./VM_normFlength);
VM_ForceVel = polyval(muscles.p_VM_ForceVel,dtheta_exo)- (polyval(muscles.p_VM_ForceVel,0)-1);

VM_momArm_hip = polyvaln(muscles.p_VM_momArm_hip,theta_exo);

% VASTUS LATERALIS

VL_actFibForce = polyvaln(muscles.p_VL_actFibForce,theta_exo);
VL_pasFibForce = polyvaln(muscles.p_VL_pasFibForce,theta_exo);
VL_momArm_knee = polyvaln(muscles.p_VL_momArm_knee,theta_exo);
%VL_momArm_deri = polyval(muscles.p_VL_momArm_deri,theta_exo);
VL_musTenLength = polyvaln(muscles.p_VL_musTenLength,theta_exo);
VL_normFlength = polyvaln(muscles.p_VL_normFlength,theta_exo);
VL_phi = asin(sin(muscles.VL_phi0)./VL_normFlength);
VL_ForceVel = polyval(muscles.p_VL_ForceVel,dtheta_exo)- (polyval(muscles.p_VL_ForceVel,0)-1);

VL_momArm_hip = polyvaln(muscles.p_VL_momArm_hip,theta_exo);

% BISCEPS FEMORIS

BF_actFibForce = polyvaln(muscles.p_BF_actFibForce,theta_exo);
BF_pasFibForce = polyvaln(muscles.p_BF_pasFibForce,theta_exo);
BF_momArm_knee = polyvaln(muscles.p_BF_momArm_knee,theta_exo);
%BF_momArm_deri = polyval(muscles.p_BF_momArm_deri,theta_exo);
BF_musTenLength = polyvaln(muscles.p_BF_musTenLength,theta_exo);
BF_normFlength = polyvaln(muscles.p_BF_normFlength,theta_exo);
BF_phi = asin(sin(muscles.BF_phi0)./BF_normFlength);
BF_ForceVel = polyval(muscles.p_BF_ForceVel,dtheta_exo)- (polyval(muscles.p_BF_ForceVel,0)-1);

BF_momArm_hip = polyvaln(muscles.p_BF_momArm_hip,theta_exo);

% SEMITENDINEO.

SM_actFibForce = polyvaln(muscles.p_SM_actFibForce,theta_exo);
SM_pasFibForce = polyvaln(muscles.p_SM_pasFibForce,theta_exo);
SM_momArm_knee = polyvaln(muscles.p_SM_momArm_knee,theta_exo);
%SM_momArm_deri = polyval(muscles.p_SM_momArm_deri,theta_exo);
SM_musTenLength = polyvaln(muscles.p_SM_musTenLength,theta_exo);
SM_normFlength = polyvaln(muscles.p_SM_normFlength,theta_exo);
SM_phi = asin(sin(muscles.SM_phi0)./SM_normFlength);
SM_ForceVel = polyval(muscles.p_SM_ForceVel,dtheta_exo)- (polyval(muscles.p_SM_ForceVel,0)-1);

SM_momArm_hip = polyvaln(muscles.p_SM_momArm_hip,theta_exo);

% VASTUS INTERMEDIUS

VI_actFibForce = polyvaln(muscles.p_VI_actFibForce,theta_exo);
VI_pasFibForce = polyvaln(muscles.p_VI_pasFibForce,theta_exo);
VI_momArm_knee = polyvaln(muscles.p_VI_momArm_knee,theta_exo);
%VI_momArm_deri = polyval(muscles.p_VI_momArm_deri,theta_exo);
VI_musTenLength = polyvaln(muscles.p_VI_musTenLength,theta_exo);
VI_normFlength = polyvaln(muscles.p_VI_normFlength,theta_exo);
VI_phi = asin(sin(muscles.VI_phi0)./VI_normFlength);
VI_ForceVel = polyval(muscles.p_VI_ForceVel,dtheta_exo)- (polyval(muscles.p_VI_ForceVel,0)-1);

VI_momArm_hip = polyvaln(muscles.p_VI_momArm_hip,theta_exo);

%%%%%%%%%%%%%%%%%%%%%%%%%%%

%RF
alpha1 =param(7);
RF_force_m = alpha1*(RF_actFibForce.*RF_ForceVel.*a1 + RF_pasFibForce);
RF_force = alpha1*(RF_actFibForce.*RF_ForceVel.*a1 + RF_pasFibForce).*cos(RF_phi);

RF_Tau_knee = RF_force.*RF_momArm_knee;
RF_sigma_knee = alpha1*(RF_actFibForce*RF_ForceVel)*cos(RF_phi)*RF_momArm_knee;

RF_Tau_hip = RF_force.*RF_momArm_hip;
RF_sigma_hip = alpha1*(RF_actFibForce*RF_ForceVel)*cos(RF_phi)*RF_momArm_hip;

%VM
alpha2 = param(8);
VM_force_m = alpha2*(VM_actFibForce.*VM_ForceVel.*a2 + VM_pasFibForce);
VM_force = alpha2*(VM_actFibForce.*VM_ForceVel.*a2 + VM_pasFibForce).*cos(VM_phi);

VM_Tau_knee = VM_force.*VM_momArm_knee;
VM_sigma_knee = alpha2*(VM_actFibForce*VM_ForceVel)*cos(VM_phi)*VM_momArm_knee;

VM_Tau_hip = VM_force.*VM_momArm_hip;
VM_sigma_hip = alpha2*(VM_actFibForce*VM_ForceVel)*cos(VM_phi)*VM_momArm_hip;

%VL
alpha3 = param(9);
VL_force_m = alpha3*(VL_actFibForce.*VL_ForceVel.*a3 + VL_pasFibForce);
VL_force = alpha3*(VL_actFibForce.*VL_ForceVel.*a3 + VL_pasFibForce).*cos(VL_phi);

VL_Tau_knee = VL_force.*VL_momArm_knee;
VL_sigma_knee = alpha3*(VL_actFibForce*VL_ForceVel)*cos(VL_phi)*VL_momArm_knee;

VL_Tau_hip = VL_force.*VL_momArm_hip;
VL_sigma_hip = alpha3*(VL_actFibForce*VL_ForceVel)*cos(VL_phi)*VL_momArm_hip;

%BF
alpha4 = param(10);
BF_force_m = alpha4*(BF_actFibForce.*BF_ForceVel.*a4 + BF_pasFibForce);
BF_force = alpha4*(BF_actFibForce.*BF_ForceVel.*a4 + BF_pasFibForce).*cos(BF_phi);

BF_Tau_knee = BF_force.*BF_momArm_knee;
BF_sigma_knee = alpha4*(BF_actFibForce*BF_ForceVel)*cos(BF_phi)*BF_momArm_knee;

BF_Tau_hip = BF_force.*BF_momArm_hip;
BF_sigma_hip = alpha4*(BF_actFibForce*BF_ForceVel)*cos(BF_phi)*BF_momArm_hip;

%SM
alpha5 = param(11);
SM_force_m = alpha5*(SM_actFibForce.*SM_ForceVel.*a5 + SM_pasFibForce);
SM_force = alpha5*(SM_actFibForce.*SM_ForceVel.*a5 + SM_pasFibForce).*cos(SM_phi);

SM_Tau_knee = SM_force.*SM_momArm_knee;
SM_sigma_knee = alpha5*(SM_actFibForce*SM_ForceVel)*cos(SM_phi)*SM_momArm_knee;

SM_Tau_hip = SM_force.*SM_momArm_hip;
SM_sigma_hip = alpha5*(SM_actFibForce*SM_ForceVel)*cos(SM_phi)*SM_momArm_hip;

%VI
alpha6 = param(12);
VI_force_m = alpha6*(VI_actFibForce.*VI_ForceVel.*a6 + VI_pasFibForce);
VI_force = alpha6*(VI_actFibForce.*VI_ForceVel.*a6 + VI_pasFibForce).*cos(VI_phi);

VI_Tau_knee = VI_force.*VI_momArm_knee;
VI_sigma_knee = alpha6*(VI_actFibForce*VI_ForceVel)*cos(VI_phi)*VI_momArm_knee;

VI_Tau_hip = VI_force.*VI_momArm_hip;
VI_sigma_hip = alpha6*(VI_actFibForce*VI_ForceVel)*cos(VI_phi)*VI_momArm_hip;

 %figure;plot(RF_force,'b');hold on;plot(VM_force,'r');plot(VL_force,'g');plot(VI_force,'m');plot(SM_force,'c');plot(BF_force,'k');
% 
% figure(3);plot(RF_actFibForce.*RF_ForceVel.*a1,'b');hold on;plot(VM_actFibForce.*VM_ForceVel.*a2,'r');plot(VL_actFibForce.*VL_ForceVel.*a3,'g');
%   plot(VI_actFibForce.*VI_ForceVel.*a6,'m');plot(SM_actFibForce.*SM_ForceVel.*a5,'c');plot(BF_actFibForce.*BF_ForceVel.*a4,'k');
% 
% figure(6);plot(RF_pasFibForce,'b');hold on;plot(VM_pasFibForce,'r');plot(VL_pasFibForce,'g');
%   plot(VI_pasFibForce,'m');plot(SM_pasFibForce,'c');plot(BF_pasFibForce,'k');
% 
% 
% figure(4);plot(RF_momArm,'b');hold on;plot(VM_momArm,'r');plot(VL_momArm,'g');plot(VI_momArm,'m');plot(SM_momArm,'c');plot(BF_momArm,'k');
% 
%   
 %figure;plot(RF_Tau);hold on;plot(VM_Tau,'r');plot(VL_Tau,'g');plot(VI_Tau,'m');plot(SM_Tau,'c');plot(BF_Tau,'k');

Tau(1) = RF_Tau_hip + BF_Tau_hip + SM_Tau_hip;

Tau(2) = RF_Tau_knee + VM_Tau_knee + VL_Tau_knee + BF_Tau_knee + SM_Tau_knee + VI_Tau_knee;

%K = RF_momArm_deri.*RF_force_m + VM_momArm_deri.*VM_force_m + VL_momArm_deri.*VL_force_m ...
%    + BF_momArm_deri.*BF_force_m + SM_momArm_deri.*SM_force_m + VI_momArm_deri.*VI_force_m;

K(1) = paramK(1)*(RF_Tau_hip - BF_Tau_hip - SM_Tau_hip) + paramK(2);
K(2) = paramK(1)*(RF_Tau_knee + VM_Tau_knee + VL_Tau_knee - BF_Tau_knee - SM_Tau_knee + VI_Tau_knee) + paramK(2);

Sigma(1) = RF_sigma_hip + VM_sigma_hip + VL_sigma_hip + VI_sigma_hip; 
Sigma(2) = BF_sigma_hip + SM_sigma_hip;

Sigma(3) = RF_sigma_knee + VM_sigma_knee + VL_sigma_knee + VI_sigma_knee; 
Sigma(4) = BF_sigma_knee + SM_sigma_knee;

Sigma(5) = 1;%GS_sigma_knee + ....

return

