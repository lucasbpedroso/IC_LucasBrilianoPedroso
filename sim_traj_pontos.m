function [tempo, pos_quadril, pos_joelho] = sim_traj_pontos()
% EXP002/EXP003 - Le os 52 pontos medidos escritos em sim_traj_walking.m
% (sem copia-los), para que spline e Fourier usem exatamente os mesmos dados
% que o polinomio original. Nao altera sim_traj_walking.m.
txt = fileread(which('sim_traj_walking.m'));
tempo       = ler(txt, 'tempo');
pos_quadril = ler(txt, 'pos_quadril');
pos_joelho  = ler(txt, 'pos_joelho');
end

function v = ler(txt, nome)
tok = regexp(txt, [nome '\s*=\s*\[([^\]]*)\];'], 'tokens', 'once');
if isempty(tok), error('sim_traj_pontos: vetor %s nao encontrado', nome); end
s = regexprep(strrep(tok{1}, '...', ' '), '\s+', ' ');   % junta as linhas
v = str2num(['[' s ']']); %#ok<ST2NM>
v = v(:)';
end
