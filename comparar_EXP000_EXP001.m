function C = comparar_EXP000_EXP001(arq0, arq1, ciclo)
%% ============================================================
% COMPARACAO EXP000 (janela original) x EXP001 (janela simetrica)
%
%   C = comparar_EXP000_EXP001('EXP000_workspace.mat', 'EXP001_workspace.mat');
%
% Le os dois workspaces salvos (nao usa o workspace atual) e gera:
%   1) fase da perna em relacao a S_t (ponto mais proximo em TODO o ciclo)
%   2) angulo do quadril em um ciclo   3) angulo do joelho em um ciclo
% Nao altera o simulador.
%% ============================================================

if nargin < 3, ciclo = 4; end
v = {'q','q_d','time','n_pontos','tempo_max','tempo_ajuste'};
A = load(arq0, v{:});
B = load(arq1, v{:});

Np = A.n_pontos;
Tc = A.tempo_max*A.tempo_ajuste;
t  = A.time;
P  = A.q_d(:,1:Np);

fA = fase_perna(A.q, P, t, Tc, Np);      % amostras (+ adiantada, - atrasada)
fB = fase_perna(B.q, P, t, Tc, Np);
wj = 50;
if exist(arq1, 'file') && any(strcmp('w_janela', who('-file', arq1)))
    S = load(arq1, 'w_janela'); wj = S.w_janela;
end

ini = (ciclo-1)*Tc;  fim = (ciclo+1)*Tc;      % dois ciclos
k = t >= ini & t < fim;
tk = t(k);

%% FIGURA 1 - FASE DA PERNA
f(1) = nova_figura();
h(1) = plot(t(k), 100*fA(k)/Np, '-k', 'LineWidth', 1.2); hold on;
h(2) = plot(t(k), 100*fB(k)/Np, '-r', 'LineWidth', 1.5);
h(3) = plot(tk([1 end]), [0 0], '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1);
plot(tk([1 end]), [1 1]*100*100/Np, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1);
h(4) = plot(tk([1 end]), -[1 1]*100*wj/Np, ':m', 'LineWidth', 1.5);
plot(tk([1 end]), [1 1]*100*wj/Np, ':m', 'LineWidth', 1.5);
grid on;
xlabel('Tempo (s)');
ylabel('Fase da perna - S_t (% do ciclo)');
title('Posição da perna ao longo do caminho em relação ao tempo');
legend(h, 'EXP000 (janela original)', 'EXP001 (janela simétrica)', ...
          'Limites da janela original', 'Limites da janela simétrica', 'Location', 'best');
estilo();

%% FIGURAS 2 E 3 - ANGULOS EM UM CICLO
k1 = t >= ini & t < ini + Tc;
nomes = {'quadril','joelho'};
for j = 1:2
    conv = @(x) (j==1)*(x*180/pi + 90) + (j==2)*(-x*180/pi);
    f(end+1) = nova_figura();
    g(1) = plot(t(k1), conv(A.q_d(j,k1)), '-b', 'LineWidth', 2); hold on;
    g(2) = plot(t(k1), conv(A.q(j,k1)), '--k', 'LineWidth', 1.2);
    g(3) = plot(t(k1), conv(B.q(j,k1)), '-r', 'LineWidth', 1.5);
    grid on;
    xlabel('Tempo (s)');
    ylabel(sprintf('Ângulo do %s (graus)', nomes{j}));
    title(sprintf('Ângulo do %s no %dº ciclo', nomes{j}, ciclo));
    legend(g, 'Trajetória ideal q_d(t)', 'EXP000 (janela original)', ...
              'EXP001 (janela simétrica)', 'Location', 'best');
    estilo();
end

reg = t >= Tc;   % a partir do 2o ciclo
fprintf('\nFase da perna em relacao a S_t (regime, amostras): EXP000 media %.1f | EXP001 media %.1f\n', ...
        mean(fA(reg)), mean(fB(reg)));
C = struct('fase_EXP000', fA, 'fase_EXP001', fB, 'figuras', f);
end

function fa = fase_perna(q, P, t, Tc, Np)
% ponto de P mais proximo de q (sem janela), menos a referencia temporal
N = size(q,2); idx = zeros(1,N);
for a = 1:4000:N
    b = min(N, a+3999);
    D2 = bsxfun(@minus, P(1,:)', q(1,a:b)).^2 + bsxfun(@minus, P(2,:)', q(2,a:b)).^2;
    [~, idx(a:b)] = min(D2, [], 1);
end
n_passos = zeros(1,N); n = 0;
for i = 1:N
    if t(i) - n*Tc > Tc, n = n + 1; end
    n_passos(i) = n;
end
kt = mod((1:N) - n_passos*Np - 1, Np) + 1;
fa = mod(idx - kt + floor(Np/2), Np) - floor(Np/2);
end

function fig = nova_figura()
fig = figure('Color', 'w');
try, set(fig, 'Theme', 'light'); catch, end
end

function estilo()
set(gca, 'FontSize', 12, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'Layer', 'top');
set(get(gca, 'Title'), 'Color', 'k');
end
