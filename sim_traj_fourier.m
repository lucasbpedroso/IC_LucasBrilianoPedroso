function [c_quadril, c_joelho, w0] = sim_traj_fourier(K)
% EXP003 - Referencia periodica por serie de Fourier com K harmonicos,
% ajustada por minimos quadrados aos 51 pontos distintos de
% sim_traj_walking.m (o ultimo ponto e copia do primeiro e fica de fora).
% Diferente da spline, a curva NAO e obrigada a passar pelos pontos:
% ela e suave e periodica por construcao (todas as derivadas continuas).
% Avaliar com fourier_val(c, w0, t).
[tempo, pos_quadril, pos_joelho] = sim_traj_pontos();
T  = tempo(end);   w0 = 2*pi/T;
tu = tempo(1:end-1)';
A  = ones(numel(tu), 1);
for k = 1:K
    A = [A, cos(k*w0*tu), sin(k*w0*tu)]; %#ok<AGROW>
end
c = A \ [pos_quadril(1:end-1)', pos_joelho(1:end-1)'];
c_quadril = c(:,1);  c_joelho = c(:,2);
end
