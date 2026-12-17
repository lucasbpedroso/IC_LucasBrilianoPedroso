function [a_quadril,a_joelho,av_quadril,av_joelho,tempo_max,a_tau_til] = sim_traj_walking()

tempo=[0 0.02198 0.04396 0.06594 0.08792 0.1099 0.13188 0.15386 0.17584 0.19782 0.2198 0.24178 0.26376 0.28574 0.30772 0.3297 0.35168 0.37366 0.39564 0.41762 0.4396 0.46158 0.48356 0.50554 0.52752 0.5495 0.57148 0.59346 0.61544 0.63742 0.6594 0.68138 0.70336 0.72534 0.74732 0.7693 0.79128 0.81326 0.83524 0.85722 0.8792 0.90118 0.92316 0.94514 0.96712 0.9891 1.01108 1.03306 1.05504 1.07702 1.099 1.10625];

tempo_max = tempo(end);

%%Quadril%%
pos_quadril=[0.512881717	0.498828621	0.482489143	0.465339685	0.445861811	0.421235215	0.391355178	0.357251445	0.321297662	0.285500959	0.250140588	0.214623138	0.178529729	0.141999988	0.105924032	0.070930181	0.037576939	0.005951573	-0.023788838	-0.052115531	-0.079080868	-0.104841928	-0.129136911	-0.151546939	-0.171688039	-0.188739905	-0.201253916	-0.20678661	-0.202213847	-0.184673288	-0.15261159	-0.106657071	-0.049427724	0.015620697	0.084962628	0.155491383	0.22390829	0.287630261	0.344440728	0.393344854	0.434290278	0.46764352	0.493753645	0.512585748	0.524645973	0.531051332	0.533390073	0.53321554	0.531487664	0.528520604	0.523389336 0.512881717];

a_quadril = polyfit(tempo,pos_quadril,15);

vel_quadril =  (diff(pos_quadril)./diff(tempo));
vel_quadril = [vel_quadril (vel_quadril(1)+vel_quadril(end))/2];
av_quadril = polyfit(tempo,vel_quadril,15);


% pos_quadril_poly = polyval(a_quadril,tempo);
% figure;plot(tempo, pos_quadril,'b',tempo,pos_quadril_poly,'r')

% vel_quadril_poly = polyval(av_quadril,tempo);
% figure;plot(tempo, vel_quadril,'b',tempo,vel_quadril_poly,'r')

%%Joelho%%
pos_joelho=[0.112818083	0.123953283	0.147462869	0.177290545	0.20546016	0.226753176	0.237347325	0.236090688	0.226805536	0.213279235	0.1969255	0.179000968	0.160448118	...
    0.142279241	0.125209921	0.109449597	0.094980818	0.082065381	0.07119198	0.062779493	0.057578412	0.056234508	0.059655354	0.068888146	0.084735735	0.108210414	0.141092417	...
    0.18537142	0.243386164	0.317318311	0.407726367	0.512097056	0.623920301	0.733073192	0.828839408	0.902928635	0.950785563	0.971293182	0.965167076	0.933786056	0.87936669	...
    0.804910944	0.714223637	0.61151101	0.502672278	0.394950556	0.295955481	0.213191968	0.15255923	0.117076686	0.105016461 0.112818083];

a_joelho = polyfit(tempo,pos_joelho,15);

% mult = [15:-1:0];
% av_joelho_2 = a_joelho.*mult;
% av_joelho_2 = av_joelho_2(1:15);

vel_joelho =  (diff(pos_joelho)./diff(tempo));
vel_joelho = [vel_joelho (vel_joelho(1)+vel_joelho(end))/2];
av_joelho = polyfit(tempo,vel_joelho,15);

% pos_joelho_poly = polyval(a_joelho,tempo);
% figure;plot(tempo, pos_joelho,'b',tempo,pos_joelho_poly,'r')

% vel_joelho_poly = polyval(av_joelho,tempo);
% vel_joelho_poly_2 = polyval(av_joelho_2,tempo);
% figure;plot(tempo, vel_joelho,'b',tempo,vel_joelho_poly,'r',tempo,vel_joelho_poly_2,'g')


tau_til = [diff(pos_quadril);diff(pos_joelho)]./norm([diff(pos_quadril);diff(pos_joelho)]);
tau_til = [tau_til (tau_til(:,1)+tau_til(:,end))/2];
a_tau_til(1,:) = polyfit(tempo,tau_til(1,:),15);
a_tau_til(2,:) = polyfit(tempo,tau_til(2,:),15);

