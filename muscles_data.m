%clear all
%close all

function muscles = muscles_data()

addpath('PolyfitnTools')
import org.opensim.modeling.*
opensimModel = Model('gait2392_simbody.osim');

muscles.rect_fem_r.value = 1;
muscles.vas_med_r.value = 1;
muscles.vas_lat_r.value = 1;
muscles.bifemlh_r.value = 1;
muscles.semiten_r.value = 1;
muscles.vas_int_r.value = 1;

muscles.sar_r.value = 1;
muscles.semimem_r.value = 1;

muscles.med_gas_r.value = 1;
muscles.lat_gas_r.value = 1;
muscles.grac_r.value = 1;
muscles.bifemsh_r.value = 1;

a = 1;
muscles = getCurvesfromMot(opensimModel, muscles, a);

vel=[-1:1];
muscles = getVelocityCurvesfromMot(opensimModel, muscles,vel);


%__________________________________________________________________________
%
%FORÇAS MUSCULARES
%__________________________________________________________________________

% RECTUS FEMORIS.
RF = muscles.rect_fem_r.data;

% x = reshape(RF(:,2),[11,11]);
% x = x(1,:)';
% y = reshape(RF(:,3),[11,11]);
% y = y (:,1);
% z = reshape(RF(:,4),[11,11]);
% figure;mesh(x,y,z);

muscles.p_RF_actFibForce = polyfitn([RF(:,2) RF(:,3)],RF(:,4),4);

% zpred = polyvaln(muscles.p_RF_actFibForce,[RF(:,2) RF(:,3)]);
% zpred = reshape(zpred,11,11);
% hold on
% mesh(x,y,zpred);

muscles.p_RF_pasFibForce = polyfitn([RF(:,2) RF(:,3)],RF(:,5),4);
muscles.p_RF_momArm_knee = polyfitn([RF(:,2) RF(:,3)],RF(:,6),4);
%muscles.p_RF_momArm_deri = muscles.p_RF_momArm(1:4).*[4 3 2 1];
muscles.p_RF_musTenLength = polyfitn([RF(:,2) RF(:,3)],RF(:,7),4);
muscles.p_RF_normFlength = polyfitn([RF(:,2) RF(:,3)],RF(:,8),4);
muscles.RF_phi0 = 0.08726646;
muscles.p_RF_ForceVel = polyfit(vel,muscles.rect_fem_r.ForceVelocity,7);

muscles.p_RF_momArm_hip = polyfitn([RF(:,2) RF(:,3)],RF(:,9),4);

% figure;plot(vel,muscles.rect_fem_r.ForceVelocity)
% hold on;plot(vel,polyval(muscles.p_RF_ForceVel,vel));


% VASTUS MEDIALIS
VM = muscles.vas_med_r.data;

muscles.p_VM_actFibForce = polyfitn([VM(:,2) VM(:,3)],VM(:,4),4);
muscles.p_VM_pasFibForce = polyfitn([VM(:,2) VM(:,3)],VM(:,5),4);
muscles.p_VM_momArm_knee = polyfitn([VM(:,2) VM(:,3)],VM(:,6),4);
%muscles.p_VM_momArm_deri = muscles.p_VM_momArm(1:4).*[4 3 2 1];
muscles.p_VM_musTenLength = polyfitn([VM(:,2) VM(:,3)],VM(:,7),4);
muscles.p_VM_normFlength = polyfitn([VM(:,2) VM(:,3)],VM(:,8),4);
muscles.VM_phi0 = 0.08726646;
muscles.p_VM_ForceVel = polyfit(vel,muscles.vas_med_r.ForceVelocity,7);

muscles.p_VM_momArm_hip = polyfitn([VM(:,2) VM(:,3)],VM(:,9),4);

% VASTUS LATERALIS
VL = muscles.vas_lat_r.data;

muscles.p_VL_actFibForce = polyfitn([VL(:,2) VL(:,3)],VL(:,4),4);
muscles.p_VL_pasFibForce = polyfitn([VL(:,2) VL(:,3)],VL(:,5),4);
muscles.p_VL_momArm_knee = polyfitn([VL(:,2) VL(:,3)],VL(:,6),4);
%muscles.p_VL_momArm_deri = muscles.p_VL_momArm(1:4).*[4 3 2 1];
muscles.p_VL_musTenLength = polyfitn([VL(:,2) VL(:,3)],VL(:,7),4);
muscles.p_VL_normFlength = polyfitn([VL(:,2) VL(:,3)],VL(:,8),4);
muscles.VL_phi0 = 0.08726646;
muscles.p_VL_ForceVel = polyfit(vel,muscles.vas_lat_r.ForceVelocity,7);

muscles.p_VL_momArm_hip = polyfitn([VL(:,2) VL(:,3)],VL(:,9),4);

% BISCEPS FEMORIS
BF = muscles.bifemlh_r.data;

BF(5,5) = 0.1;
muscles.p_BF_actFibForce = polyfitn([BF(:,2) BF(:,3)],BF(:,4),4);
muscles.p_BF_pasFibForce = polyfitn([BF(:,2) BF(:,3)],BF(:,5),4);
muscles.p_BF_momArm_knee = polyfitn([BF(:,2) BF(:,3)],BF(:,6),4);
%muscles.p_BF_momArm_deri = muscles.p_BF_momArm(1:4).*[4 3 2 1];
muscles.p_BF_musTenLength = polyfitn([BF(:,2) BF(:,3)],BF(:,7),4);
muscles.p_BF_normFlength = polyfitn([BF(:,2) BF(:,3)],BF(:,8),4);
muscles.BF_phi0 = 0.0;
muscles.p_BF_ForceVel = polyfit(vel,muscles.bifemlh_r.ForceVelocity,7);

muscles.p_BF_momArm_hip = polyfitn([BF(:,2) BF(:,3)],BF(:,9),4);

% SEMITENDINEO.
SM = muscles.semiten_r.data;

SM(5,5) = 0.1;
muscles.p_SM_actFibForce = polyfitn([SM(:,2) SM(:,3)],SM(:,4),4);
muscles.p_SM_pasFibForce = polyfitn([SM(:,2) SM(:,3)],SM(:,5),4);
muscles.p_SM_momArm_knee = polyfitn([SM(:,2) SM(:,3)],SM(:,6),4);
%muscles.p_SM_momArm_deri = muscles.p_SM_momArm(1:4).*[4 3 2 1];
muscles.p_SM_musTenLength = polyfitn([SM(:,2) SM(:,3)],SM(:,7),4);
muscles.p_SM_normFlength = polyfitn([SM(:,2) SM(:,3)],SM(:,8),4);
muscles.SM_phi0 = 0.08726646;
muscles.p_SM_ForceVel = polyfit(vel,muscles.semiten_r.ForceVelocity,7);

muscles.p_SM_momArm_hip = polyfitn([SM(:,2) SM(:,3)],SM(:,9),4);

% VASTUS INTERMEDIUS
VI = muscles.vas_int_r.data;

muscles.p_VI_actFibForce = polyfitn([VI(:,2) VI(:,3)],VI(:,4),4);
muscles.p_VI_pasFibForce = polyfitn([VI(:,2) VI(:,3)],VI(:,5),4);
muscles.p_VI_momArm_knee = polyfitn([VI(:,2) VI(:,3)],VI(:,6),4);
%muscles.p_VI_momArm_deri = muscles.p_VI_momArm(1:4).*[4 3 2 1];
muscles.p_VI_musTenLength = polyfitn([VI(:,2) VI(:,3)],VI(:,7),4);
muscles.p_VI_normFlength = polyfitn([VI(:,2) VI(:,3)],VI(:,8),4);
muscles.VI_phi0 = 0.08726646;
muscles.p_VI_ForceVel = polyfit(vel,muscles.vas_int_r.ForceVelocity,7);

muscles.p_VI_momArm_hip = polyfitn([VI(:,2) VI(:,3)],VI(:,9),4);

muscles.param = [-2;-2;-2;-2;-2;-2;1;1;1;1;1;1];
muscles.paramK = [1;1];

muscles.MVC = [1;1;1;1;1;1];


