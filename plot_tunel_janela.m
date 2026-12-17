function R = plot_tunel_janela(op)
%% ============================================================
% TUNEL VIRTUAL E JANELA MOVEL - ANALISE NO ESPACO ARTICULAR
%
% Rodar apos a simulacao (sim_twolink -> Start Simulation):
%   plot_tunel_janela
%   op.wdb_variavel = true; plot_tunel_janela(op)   % w_db(S) variavel (proposta)
%
% E uma funcao (e nao um script) para nao sobrescrever variaveis
% do simulador no workspace. O arquivo NAO altera o simulador.
%
% v2 (EXP001): se o workspace tiver w_janela e i_ref (sim_loop com
% janela simetrica), a janela do simulador passa a ser
% [k_0 - w_janela, k_0 + w_janela] e a fase escolhida vem de i_ref.
% Sem essas variaveis, o comportamento e o mesmo da v1 (EXP000).
%% ============================================================

if nargin < 1, op = struct(); end
op = preencher(op, struct( ...
    'passo_grade_deg',   0.2, ...
    'wdb_variavel',      false, ...
    'fator_max',         3, ...
    'S_centro',          0.0, ...
    'sigma_S',           0.08, ...
    'ciclo',             3, ...
    'fases',             [0.10 0.35 0.60 0.85], ...
    'w_window_amostras', []));


%% ============================================================
% LEITURA DO WORKSPACE DA SIMULACAO
%% ============================================================

nomes = {'q','q_d','time','i_dist','eq','w_db', ...
         'n_pontos','n_pontos_box','tempo_max','tempo_ajuste'};

for k = 1:numel(nomes)
    if ~evalin('base', sprintf('exist(''%s'',''var'')', nomes{k}))
        error('Variavel "%s" nao encontrada. Rode a simulacao antes.', nomes{k});
    end
    W.(nomes{k}) = evalin('base', nomes{k});
end

Np = W.n_pontos;
Nb = W.n_pontos_box;
N  = numel(W.time);
Tc = W.tempo_max*W.tempo_ajuste;

% janela do simulador: deslocamentos [a, b] em torno de k_0
simetrica = evalin('base', 'exist(''w_janela'',''var'') && exist(''i_ref'',''var'')');
if simetrica
    Wj    = evalin('base', 'w_janela');
    i_ref = evalin('base', 'i_ref');
    ja = -Wj;  jb = Wj;                        % v2: janela simetrica
else
    ja = 0;    jb = Nb;                        % v1: janela so para frente
end

if isempty(op.w_window_amostras)
    if simetrica, op.w_window_amostras = Wj; else, op.w_window_amostras = Nb; end
end


%% ============================================================
% TRAJETORIAS EM GRAUS
% q_hip = q1*180/pi + 90 ; q_knee = -q2*180/pi  (sim_var.m)
%% ============================================================

P  = [W.q_d(1,1:Np)*180/pi + 90; -W.q_d(2,1:Np)*180/pi];   % referencia (1 ciclo)
Q  = [W.q(1,:)*180/pi + 90;      -W.q(2,:)*180/pi];        % executado
Sc = (0:Np-1)/Np;                                         % fase de cada ponto


%% ============================================================
% LARGURA DO TUNEL
%% ============================================================

w0 = W.w_db(:)*180/pi;

if op.wdb_variavel
    dS = abs(mod(Sc - op.S_centro + 0.5, 1) - 0.5);
    Wd = w0*(1 + (op.fator_max - 1)*exp(-0.5*(dS/op.sigma_S).^2));
    texto_w = sprintf('w_{db}(S) variável (proposta: fator %.1f)', op.fator_max);
else
    Wd = repmat(w0, 1, Np);
    texto_w = sprintf('w_{db} = [%.2f ; %.2f] graus', w0(1), w0(2));
end


%% ============================================================
% TUNEL EXATO (REGRA DO SIM_LOOP)
% ponto mais proximo + zona morta por articulacao
%% ============================================================

margem = max(Wd(:)) + 2;

hx = (min(P(1,:))-margem):op.passo_grade_deg:(max(P(1,:))+margem);
ky = (min(P(2,:))-margem):op.passo_grade_deg:(max(P(2,:))+margem);

[HH, KK] = meshgrid(hx, ky);
G = [HH(:)'; KK(:)'];

idx = vizinho_mais_proximo(P, G);
M_exato = reshape(all(abs(P(:,idx) - G) <= 0.5*Wd(:,idx), 1), size(HH));


%% ============================================================
% UNIAO DOS RETANGULOS (FAIXA USUALMENTE DESENHADA)
%% ============================================================

M_uniao = false(size(HH));

for k = 1:Np
    M_uniao(abs(ky - P(2,k)) <= 0.5*Wd(2,k), ...
            abs(hx - P(1,k)) <= 0.5*Wd(1,k)) = true;
end


%% ============================================================
% FRACAO DO MOVIMENTO DENTRO DO TUNEL
%% ============================================================

iq = vizinho_mais_proximo(P, Q);

fr_geo = mean(all(abs(P(:,iq) - Q) <= 0.5*Wd(:,iq), 1));   % sem janela
fr_sim = mean(all(W.eq == 0, 1));                            % criterio do sim_loop


%% ============================================================
% JANELA MOVEL (RECALCULADA COMO NO SIM_LOOP)
%% ============================================================

n_passos = zeros(1,N);
n = 0;

for i = 1:N
    if W.time(i) - n*Tc > Tc
        n = n + 1;
    end
    n_passos(i) = n;
end

k0    = (1:N) - n_passos*Np;                   % inicio da janela
S_t   = mod(k0-1, Np)/Np;                      % fase pelo tempo (Eq. 1)
if simetrica
    S_sel = (i_ref(:)' - 1)/Np;                % fase escolhida (Eq. 3)
else
    S_sel = mod(k0 + W.i_dist(:)' - 2, Np)/Np; % fase escolhida (Eq. 3)
end
pos_ref = W.i_dist(:)' - 1 + ja;               % deslocamento escolhido (amostras)
dS_t  = mod(S_sel - S_t + 0.5, 1) - 0.5;       % avanco (+) / atraso (-)


%% ============================================================
% FIGURA 1 - TUNEL VIRTUAL NO ESPACO ARTICULAR
%% ============================================================

f(1) = nova_figura();

desenhar_tunel(hx, ky, M_exato, 0.80);
hold on;

[~, h(1)] = contour(hx, ky, double(M_uniao), [0.5 0.5], ...
                    'LineColor', [0.3 0.3 0.3], 'LineStyle', '--');

h(2) = plot(P(1,[1:end 1]), P(2,[1:end 1]), '-b', 'LineWidth', 2);
h(3) = plot(Q(1,:), Q(2,:), '-r', 'LineWidth', 1.2);
h(4) = plot(nan, nan, 's', 'MarkerFaceColor', [0.8 0.8 0.8], ...
            'MarkerEdgeColor', 'none', 'MarkerSize', 10);

grid on;

xlabel('Ângulo do quadril (graus)');
ylabel('Ângulo do joelho (graus)');

title({'Túnel virtual no espaço articular', texto_w});

legend(h, 'União dos retângulos', ...
          'Trajetória ideal q_d', ...
          'Movimento realizado q', ...
          'Túnel virtual (regra do sim\_loop)', ...
          'Location', 'best');

estilo();


%% ============================================================
% FIGURAS 2 A 5 - JANELA MOVEL EM INSTANTES DO CICLO
%% ============================================================

inicio_ciclo = (op.ciclo-1)*Np;

for s = 1:numel(op.fases)

    k = min(N, inicio_ciclo + 1 + round(op.fases(s)*Np));

    f(end+1) = nova_figura();

    desenhar_tunel(hx, ky, M_exato, 0.88);
    hold on;

    hj = [plot(P(1,[1:end 1]), P(2,[1:end 1]), '-b', 'LineWidth', 1.5), ...
          desenhar_janela(P, Np, k0(k), ja, jb, op.w_window_amostras, pos_ref(k), Q(:,k))];

    grid on;

    xlabel('Ângulo do quadril (graus)');
    ylabel('Ângulo do joelho (graus)');

    title(sprintf('Janela móvel: t = %.2f s (S_t = %.2f)', W.time(k), S_t(k)));

    legend(hj, 'Trajetória ideal q_d', ...
               'Janela do artigo (\pm w_{window})', ...
               texto_janela_sim(ja, jb), ...
               'Referência temporal q_d(k_0)', ...
               'Referência escolhida', ...
               'Posição da perna q', ...
               'Location', 'best');

    estilo();
end


%% ============================================================
% FIGURA 6 - FASE ESCOLHIDA E LIMITES DAS JANELAS
%% ============================================================

f(end+1) = nova_figura();

h6(1) = plot(W.time, S_t, '-k', 'LineWidth', 1);
hold on;

h6(2) = plot(W.time, S_sel, '-b', 'LineWidth', 1.5);
h6(3) = plot(W.time, mod(S_t + jb/Np, 1), '--r', 'LineWidth', 1);
if ja ~= 0, plot(W.time, mod(S_t + ja/Np, 1), '--r', 'LineWidth', 1); end
h6(4) = plot(W.time, mod(S_t - op.w_window_amostras/Np, 1), ':m', 'LineWidth', 1.2);
plot(W.time, mod(S_t + op.w_window_amostras/Np, 1), ':m', 'LineWidth', 1.2);

grid on;

xlabel('Tempo (s)');
ylabel('Fase S');

title('Seleção da referência dentro da janela');

legend(h6, 'S_t (tempo)', ...
           'S escolhida', ...
           'Limites do simulador', ...
           'Limites do artigo (\pm w_{window})', ...
           'Location', 'best');

estilo();


%% ============================================================
% FIGURA 7 - AVANCO OU ATRASO DA REFERENCIA
%% ============================================================

f(end+1) = nova_figura();

h7(1) = plot(W.time, dS_t*100, '-b', 'LineWidth', 1.5);
hold on;

h7(2) = plot(W.time([1 end]), [1 1]*ja/Np*100, '--r', 'LineWidth', 1);
plot(W.time([1 end]), [1 1]*jb/Np*100, '--r', 'LineWidth', 1);
h7(3) = plot(W.time([1 end]),  [1 1]*op.w_window_amostras/Np*100, ':m', 'LineWidth', 1.2);
plot(W.time([1 end]), -[1 1]*op.w_window_amostras/Np*100, ':m', 'LineWidth', 1.2);

grid on;

xlabel('Tempo (s)');
ylabel('S_{escolhida} - S_t (% do ciclo)');

title('Avanço (+) ou atraso (-) da referência escolhida');

legend(h7, 'Referência escolhida', ...
           'Limites do simulador', ...
           'Limites do artigo', ...
           'Location', 'best');

estilo();


%% ============================================================
% RESULTADOS NUMERICOS
%% ============================================================

fprintf('\n');
fprintf('============================================================\n');
fprintf(' TUNEL VIRTUAL E JANELA MOVEL\n');
fprintf('============================================================\n');
fprintf('Largura do tunel                         : %s\n', texto_w);
fprintf('Area tunel exato / uniao dos retangulos  : %.3f\n', nnz(M_exato)/nnz(M_uniao));
fprintf('Dentro do tunel (geometrico, sem janela) : %.1f %%\n', 100*fr_geo);
fprintf('Dentro do tunel (criterio do sim_loop)   : %.1f %%\n', 100*fr_sim);
fprintf('Janela do simulador                      : [%+d, %+d] amostras\n', ja, jb);
fprintf('Referencia na parede de tras da janela   : %.1f %%\n', 100*mean(pos_ref == ja));
fprintf('Referencia na parede da frente da janela : %.1f %%\n', 100*mean(pos_ref == jb));
fprintf('Referencia igual a referencia temporal   : %.1f %%\n', 100*mean(pos_ref == 0));
fprintf('Avanco maximo da referencia              : %d amostras (%.2f %% do ciclo)\n', ...
        max(pos_ref), 100*max(pos_ref)/Np);
fprintf('Atraso maximo da referencia              : %d amostras (%.2f %% do ciclo)\n', ...
        -min(pos_ref), -100*min(pos_ref)/Np);
fprintf('Deslocamento medio da referencia         : %+.1f amostras (%+.2f %% do ciclo)\n', ...
        mean(pos_ref), 100*mean(pos_ref)/Np);
fprintf('\n');

R = struct('hx', hx, 'ky', ky, 'tunel_exato', M_exato, 'tunel_uniao', M_uniao, ...
           'P', P, 'Wd', Wd, 'S_t', S_t, 'S_sel', S_sel, 'erro_fase', dS_t, ...
           'frac_tunel_geo', fr_geo, 'frac_tunel_sim', fr_sim, 'figuras', f, ...
           'janela_sim', [ja jb], 'desloc_ref', pos_ref, ...
           'frac_parede_tras', mean(pos_ref == ja), 'frac_parede_frente', mean(pos_ref == jb), ...
           'frac_ref_temporal', mean(pos_ref == 0));
end


%% ============================================================
% FUNCOES AUXILIARES
%% ============================================================

function idx = vizinho_mais_proximo(P, G)
% indice do ponto de P mais proximo de cada coluna de G
Ng = size(G,2);
idx = zeros(1,Ng);
for a = 1:4000:Ng
    b  = min(Ng, a+3999);
    D2 = bsxfun(@minus, P(1,:)', G(1,a:b)).^2 + ...
         bsxfun(@minus, P(2,:)', G(2,a:b)).^2;
    [~, idx(a:b)] = min(D2, [], 1);
end
end

function desenhar_tunel(hx, ky, M, tom)
% regiao do tunel em cinza; fora dela fica transparente
imagesc(hx, ky, double(M), 'AlphaData', double(M));
set(gca, 'YDir', 'normal');
colormap(gca, [1 1 1; tom tom tom]);
caxis([0 1]);
end

function h = desenhar_janela(P, Np, k0, a, b, Ww, desl, qk)
c  = @(v) mod(v-1, Np) + 1;
jw = c(k0-Ww : k0+Ww);     % janela simetrica do artigo
js = c(k0+a : k0+b);       % janela do simulador
h(1) = plot(P(1,jw), P(2,jw), '-m', 'LineWidth', 6);
h(2) = plot(P(1,js), P(2,js), '-r', 'LineWidth', 3);
h(3) = plot(P(1,c(k0)), P(2,c(k0)), 'ok', 'MarkerFaceColor', 'y', 'MarkerSize', 9);
h(4) = plot(P(1,c(k0+desl)), P(2,c(k0+desl)), 'sk', 'MarkerFaceColor', 'c', 'MarkerSize', 6);
h(5) = plot(qk(1), qk(2), '*k', 'MarkerSize', 10, 'LineWidth', 1.5);
end

function fig = nova_figura()
fig = figure('Color', 'w');
try, set(fig, 'Theme', 'light'); catch, end   % evita texto cinza no modo escuro
end

function estilo()
set(gca, 'FontSize', 12, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'Layer', 'top');
set(get(gca, 'Title'), 'Color', 'k');
end

function s = preencher(s, padrao)
f = fieldnames(padrao);
for k = 1:numel(f)
    if ~isfield(s, f{k}) || isempty(s.(f{k}))
        s.(f{k}) = padrao.(f{k});
    end
end
end

function t = texto_janela_sim(a, b)
if a == 0
    t = sprintf('Janela do simulador [k_0, k_0+%d]', b);
else
    t = sprintf('Janela do simulador [k_0%d, k_0+%d]', a, b);
end
end
