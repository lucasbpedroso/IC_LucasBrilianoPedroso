function C = comparar_EXP001_EXP002_EXP003(arq, op)
%% ============================================================
% COMPARACAO EXP001 (polinomio) x EXP002 (spline periodica) x
% EXP003 (Fourier periodica), na emenda do ciclo / contato do calcanhar
%
%   arq = {'...\EXP001\...\workspace.mat', '...\EXP002\...\workspace.mat', ...
%          '...\EXP003\...\workspace.mat'};
%   op.pasta_fig = '...\figuras';  op.pasta_sim = '...\Simulador';   % (pontos medidos)
%   C = comparar_EXP001_EXP002_EXP003(arq, op);
%
% Le os workspaces salvos (nao usa o workspace atual) e NAO altera o
% simulador. Regiao do calcanhar: referencia escolhida entre 95% e 5% do
% ciclo. Metricas calculadas a partir do 2o ciclo (regime).
%% ============================================================

if nargin < 2, op = struct(); end
if ~isfield(op, 'pasta_fig'), op.pasta_fig = fullfile(pwd, 'figuras_EXP002_EXP003'); end
if ~isfield(op, 'pasta_sim'), op.pasta_sim = ''; end
if ~isfield(op, 'ciclo'),     op.ciclo = 4; end
if ~isfield(op, 'salvar'),    op.salvar = true; end
if op.salvar && ~exist(op.pasta_fig, 'dir'), mkdir(op.pasta_fig); end

nomes = {'EXP001 (polinômio, atual)', 'EXP002 (spline periódica)', 'EXP003 (Fourier periódica)'};
cores = {[0.85 0.10 0.10], [0 0.447 0.741], [0.30 0.60 0.15]};
estilos = {'-', '--', '-.'};
r2d = 180/pi;  FS = 12;
v = {'q','qd','qdd','q_d','time','n_pontos','tempo_max','tempo_ajuste','i_ref','i_dist', ...
     'eq','tau','tau_c','tau_sup','w_janela'};

for e = 1:3
    D{e} = load(arq{e}, v{:}); %#ok<AGROW>
end
Np = D{1}.n_pontos;  Tc = D{1}.tempo_max*D{1}.tempo_ajuste;  t = D{1}.time;  N = numel(t);
dt = t(2) - t(1);

% ciclo de cada amostra (mesma regra do sim_loop)
npass = zeros(1, N); n = 0;
for i = 1:N
    if t(i) - n*Tc > Tc, n = n + 1; end
    npass(i) = n;
end
reg = npass >= 1;

% conversao para a convencao da Fig. 3 do artigo
cv = @(x) [x(1,:)*r2d + 90; -x(2,:)*r2d];

%% ============================================================
% METRICAS
%% ============================================================
fprintf('\n%-34s %14s %14s %14s\n', '', 'EXP001', 'EXP002', 'EXP003');
M = struct();
for e = 1:3
    W = D{e};
    P = W.q_d(:, 1:Np);
    passos = sqrt(sum(diff(P,1,2).^2, 1))*r2d;
    fase = (W.i_ref - 1)/Np;
    H = (fase >= 0.95 | fase < 0.05);
    dj = diff(W.i_ref);  dj = mod(dj + floor(Np/2), Np) - floor(Np/2);  dj = [1 dj];
    theta = [W.q(:,1) W.q(:,1:end-1)];
    dq = P(:, W.i_ref) - theta;
    m.emenda_ref = norm(P(:,1) - P(:,end))*r2d;
    m.passo_med  = median(passos);
    m.salto_iref = max(abs(dj(reg)));
    m.recuos     = sum(dj < 0 & reg);
    m.rmse_sel   = sqrt(mean(dq(:,reg).^2, 2))'*r2d;
    m.rmse_temp  = sqrt(mean((W.q_d(:,reg) - W.q(:,reg)).^2, 2))'*r2d;
    m.dentro     = mean(all(W.eq(:,reg) == 0, 1));
    m.dentro_H   = mean(all(W.eq(:,reg & H) == 0, 1));
    m.parede     = mean(W.i_dist(reg) == 1);
    m.qdd_H      = max(abs(W.qdd(:, reg & H)), [], 2)'*r2d;
    m.qdd_fora   = max(abs(W.qdd(:, reg & ~H)), [], 2)'*r2d;
    dtau = [zeros(2,1) abs(diff(W.tau, 1, 2))];
    m.dtau_H     = max(dtau(:, reg & H), [], 2)';
    m.dtau_fora  = max(dtau(:, reg & ~H), [], 2)';
    if e == 1, M = m; else, M(e) = m; end %#ok<AGROW>  % (MATLAB nao aceita M = struct() + M(1) = m)
end
linha = @(rot, f) fprintf('%-34s %14s %14s %14s\n', rot, f(M(1)), f(M(2)), f(M(3)));
n1 = @(x) sprintf('%.4f', x);  n2 = @(x) sprintf('%.2f / %.2f', x(1), x(2));
n0 = @(x) sprintf('%.1f / %.1f', x(1), x(2));
linha('Emenda da referencia (graus)',      @(m) n1(m.emenda_ref));
linha('Passo mediano da referencia (graus)', @(m) n1(m.passo_med));
linha('Maior salto de i_ref (amostras)',   @(m) sprintf('%d', m.salto_iref));
linha('Recuos de i_ref',                   @(m) sprintf('%d', m.recuos));
linha('RMSE ref. escolhida Q/J (graus)',   @(m) n2(m.rmse_sel));
linha('RMSE ref. temporal Q/J (graus)',    @(m) n2(m.rmse_temp));
linha('Dentro do tunel (todo o ciclo)',    @(m) sprintf('%.1f%%', 100*m.dentro));
linha('Dentro do tunel (calcanhar)',       @(m) sprintf('%.1f%%', 100*m.dentro_H));
linha('Ref. na parede de tras',            @(m) sprintf('%.1f%%', 100*m.parede));
linha('max|qdd| calcanhar Q/J (graus/s2)', @(m) n0(m.qdd_H));
linha('max|qdd| resto Q/J (graus/s2)',     @(m) n0(m.qdd_fora));
linha('max|dtau| calcanhar Q/J (N.m)',     @(m) sprintf('%.3f / %.3f', m.dtau_H(1), m.dtau_H(2)));
linha('max|dtau| resto Q/J (N.m)',         @(m) sprintf('%.3f / %.3f', m.dtau_fora(1), m.dtau_fora(2)));
for e = 2:3
    fprintf('Maior diferenca de q entre EXP%03d e EXP001: quadril %.3f | joelho %.3f graus\n', e, ...
            max(abs(D{e}.q(1,:) - D{1}.q(1,:)))*r2d, max(abs(D{e}.q(2,:) - D{1}.q(2,:)))*r2d);
end

%% ============================================================
% FIGURA 1 - REFERENCIAS PERTO DO CALCANHAR
%% ============================================================
fig = figure('Color','w'); hold on; grid on; box on;
k = [round(0.94*Np):Np, 1:round(0.04*Np)];
for e = 1:3
    R = cv(D{e}.q_d(:, k));
    plot(R(1,:), R(2,:), estilos{e}, 'Color', cores{e}, 'LineWidth', 1.8);
end
leg = nomes;
if ~isempty(op.pasta_sim)
    addpath(op.pasta_sim);
    [tp, yH, yK] = pontos(op.pasta_sim);
    Sn = tp/tp(end);  s = Sn >= 0.94 | Sn <= 0.04;
    plot(yH(s)*r2d, yK(s)*r2d, 'ko', 'MarkerSize', 5, 'MarkerFaceColor', 'k');
    leg{end+1} = 'Pontos medidos';
end
xlabel('Ângulo do quadril (graus)'); ylabel('Ângulo do joelho (graus)');
title('Referência q_d perto do contato do calcanhar');
legend(leg, 'Location', 'southeast');
set(gca, 'FontSize', FS); axis equal; xlim([27 31]); ylim([5.5 9.5]);
salvar(fig, op, 'EXP002_003_referencias_calcanhar');

%% ============================================================
% FIGURA 2 - MOVIMENTO DA PERNA PERTO DO CALCANHAR (ciclo op.ciclo)
%% ============================================================
c0 = op.ciclo*Tc;
jan = t >= c0 - 0.15*Tc & t <= c0 + 0.15*Tc;
fig = figure('Color','w'); hold on; grid on; box on;
for e = 1:3
    Q = cv(D{e}.q(:, jan));
    plot(Q(1,:), Q(2,:), estilos{e}, 'Color', cores{e}, 'LineWidth', 1.8);
end
R = cv(D{1}.q_d(:, [round(0.85*Np):Np, 1:round(0.15*Np)]));
plot(R(1,:), R(2,:), ':', 'Color', [0.4 0.4 0.4], 'LineWidth', 1.2);
xlabel('Ângulo do quadril (graus)'); ylabel('Ângulo do joelho (graus)');
title(sprintf('Movimento da perna perto do calcanhar (%dº ciclo)', op.ciclo));
legend([nomes, {'Referência do EXP001'}], 'Location', 'northwest');
set(gca, 'FontSize', FS);
salvar(fig, op, 'EXP002_003_perna_calcanhar');

%% ============================================================
% FIGURAS 3 A 6 - ACELERACAO E TORQUE NO TEMPO, PERTO DO CALCANHAR
%% ============================================================
tr = 100*(t(jan) - c0)/Tc;      % % do ciclo em torno da troca de ciclo temporal
art = {'quadril','joelho'};
for j = 1:2
    fig = figure('Color','w'); hold on; grid on; box on;
    for e = 1:3
        plot(tr, D{e}.qdd(j, jan)*r2d, estilos{e}, 'Color', cores{e}, 'LineWidth', 1.5);
    end
    xlabel('Tempo em torno da troca de ciclo (% do ciclo)');
    ylabel(sprintf('Aceleração do %s (graus/s^2)', art{j}));
    title(sprintf('Aceleração do %s perto do calcanhar', art{j}));
    legend(nomes, 'Location', 'southwest');
    set(gca, 'FontSize', FS); xlim([-15 15]);
    salvar(fig, op, sprintf('EXP002_003_aceleracao_%s', art{j}));
end
for j = 1:2
    fig = figure('Color','w'); hold on; grid on; box on;
    for e = 1:3
        plot(tr, D{e}.tau(j, jan), estilos{e}, 'Color', cores{e}, 'LineWidth', 1.5);
    end
    xlabel('Tempo em torno da troca de ciclo (% do ciclo)');
    ylabel(sprintf('Torque total no %s (N·m)', art{j}));
    title(sprintf('Torque do exoesqueleto no %s perto do calcanhar', art{j}));
    legend(nomes, 'Location', 'southwest');
    set(gca, 'FontSize', FS); xlim([-15 15]);
    salvar(fig, op, sprintf('EXP002_003_torque_%s', art{j}));
end

C = struct('metricas', M, 'nomes', {nomes});
fprintf('\nFIM comparacao EXP001 x EXP002 x EXP003\n');
end

function [tempo, yH, yK] = pontos(pasta_sim)
txt = fileread(fullfile(pasta_sim, 'sim_traj_walking.m'));
tempo = ler(txt, 'tempo'); yH = ler(txt, 'pos_quadril'); yK = ler(txt, 'pos_joelho');
end

function v = ler(txt, nome)
tok = regexp(txt, [nome '\s*=\s*\[([^\]]*)\];'], 'tokens', 'once');
s = regexprep(strrep(tok{1}, '...', ' '), '\s+', ' ');
v = str2num(['[' s ']']); %#ok<ST2NM>
v = v(:)';
end

function salvar(fig, op, nome)
estilo_claro(fig);
if op.salvar, print(fig, fullfile(op.pasta_fig, [nome '.png']), '-dpng', '-r200'); end
end

function estilo_claro(fig)
% Padrao das figuras anteriores (plot_tunel_janela): fundo branco, texto preto,
% independente do tema escuro do MATLAB.
if exist('theme', 'file'), try, theme(fig, 'light'); catch, end, end
set(fig, 'Color', 'w');
ax = findall(fig, 'Type', 'axes');
for a = ax'
    set(a, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', [0.15 0.15 0.15], ...
        'FontSize', 12, 'Layer', 'top');
    set([get(a,'Title') get(a,'XLabel') get(a,'YLabel')], 'Color', 'k');
end
lg = findall(fig, 'Type', 'legend');
for l = lg'
    set(l, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', 'k');
end
end
