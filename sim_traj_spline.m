function [pp_quadril, pp_joelho] = sim_traj_spline()
% EXP002 - Referencia por spline cubica periodica pelos MESMOS 52 pontos
% de sim_traj_walking.m (proposta do orientador).
[tempo, pos_quadril, pos_joelho] = sim_traj_pontos();
pp_quadril = spline_periodica(tempo, pos_quadril);
pp_joelho  = spline_periodica(tempo, pos_joelho);
end
