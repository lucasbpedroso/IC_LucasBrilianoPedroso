function info = salvar_experimento(exp_id, descricao, res, pasta_bd)
% SALVAR_EXPERIMENTO  Salva os dados de uma simulação em 04_BancodeDados.
%
%   Uso (depois da simulação e de res = plot_tunel_janela;):
%       salvar_experimento('EXP000', 'Caso-base, simulador original')
%       salvar_experimento('EXP000', 'Caso-base', res)
%       salvar_experimento('EXP000', 'Caso-base', res, 'C:\...\04_BancodeDados')
%
%   Cria 04_BancodeDados/<exp_id>/<exp_id>_<data_hora>/ com:
%       workspace.mat, amostras.csv, parametros.csv, metricas.csv,
%       metadados.csv, versoes_codigo.csv, dicionario_dados.csv
%   e acrescenta uma linha em 04_BancodeDados/indice_execucoes.csv.
%   Nada é sobrescrito: cada execução ganha uma pasta nova.

if nargin < 2 || isempty(descricao), descricao = ''; end
if nargin < 3 || isempty(res)
    if evalin('base', 'exist(''res'',''var'')')
        res = evalin('base', 'res');
    else
        res = [];
    end
end
if nargin < 4 || isempty(pasta_bd), pasta_bd = localizar_pasta_bd(); end

%% ==================== Pasta da execução ====================
carimbo     = datestr(now, 'yyyymmdd_HHMMSS');
execucao_id = sprintf('%s_%s', exp_id, carimbo);
pasta_exec  = fullfile(pasta_bd, exp_id, execucao_id);
if ~exist(pasta_exec, 'dir'), mkdir(pasta_exec); end

%% ==================== Variáveis da simulação ====================
nomes = {'q','qd','qdd','q_d','qd_d','time','i_dist','eq','d_center', ...
         'tau','tau_c','tau_sup','tau_m','dt','tfinal','n_pontos', ...
         'n_pontos_box','w_db','k_sup','kp','kv','tempo_max','tempo_ajuste','cont'};
V = struct();
for k = 1:numel(nomes)
    if evalin('base', sprintf('exist(''%s'',''var'')', nomes{k}))
        V.(nomes{k}) = evalin('base', nomes{k});
    end
end
obrig = {'q','q_d','time','i_dist','tau','dt','n_pontos','n_pontos_box','tempo_max','tempo_ajuste'};
falta = obrig(~isfield(V, obrig));
if ~isempty(falta)
    error('Variáveis ausentes no workspace: %s. Rode a simulação antes.', strjoin(falta, ', '));
end

N  = numel(V.time);
q  = V.q(:, 1:N);
qd = coluna_ou_nan(V, 'qd', N);
qdd = coluna_ou_nan(V, 'qdd', N);

n_passos = zeros(1, N);
np = 0;
for i = 1:N
    T = V.time(i) - np*V.tempo_max*V.tempo_ajuste;
    if T > V.tempo_max*V.tempo_ajuste, np = np + 1; end
    n_passos(i) = np;
end
k0     = (1:N) - n_passos*V.n_pontos;
idx    = k0 + V.i_dist(1:N) - 1;
q_ref  = V.q_d(:, idx);

%% ==================== workspace.mat ====================
W = struct();
lista = evalin('base', 'whos');
tipos = {'double','single','logical','char','int8','int16','int32','int64', ...
         'uint8','uint16','uint32','uint64','struct','cell'};
for k = 1:numel(lista)
    if any(strcmp(lista(k).class, tipos))
        W.(lista(k).name) = limpar(evalin('base', lista(k).name));
    end
end
if ~isempty(res)
    W.res = limpar(res);
    if isfield(W.res, 'figuras'), W.res = rmfield(W.res, 'figuras'); end
end
save(fullfile(pasta_exec, 'workspace.mat'), '-struct', 'W', '-v7');

%% ==================== amostras.csv ====================
cab = {'execucao_id','amostra','tempo_s','n_passos','inicio_janela','i_dist','indice_ref', ...
       'q1_rad','q2_rad','qd1_rads','qd2_rads','qdd1_rads2','qdd2_rads2', ...
       'q1_ref_temporal_rad','q2_ref_temporal_rad','q1_ref_sel_rad','q2_ref_sel_rad', ...
       'eq1_rad','eq2_rad','d_center','tau1_Nm','tau2_Nm','tau_c1_Nm','tau_c2_Nm', ...
       'tau_sup1_Nm','tau_sup2_Nm','tau_m1_Nm','tau_m2_Nm', ...
       'quadril_deg','joelho_deg','S_t','S_sel','erro_fase'};
M = [(1:N)', V.time(:), n_passos', k0', V.i_dist(1:N)', idx', ...
     q', qd', qdd', V.q_d(:,1:N)', q_ref', ...
     coluna_ou_nan(V,'eq',N)', linha_ou_nan(V,'d_center',N)', ...
     V.tau(:,1:N)', coluna_ou_nan(V,'tau_c',N)', coluna_ou_nan(V,'tau_sup',N)', ...
     coluna_ou_nan(V,'tau_m',N)', ...
     (q(1,:)*180/pi + 90)', (-q(2,:)*180/pi)', ...
     campo_ou_nan(res,'S_t',N)', campo_ou_nan(res,'S_sel',N)', campo_ou_nan(res,'erro_fase',N)'];

fid = fopen(fullfile(pasta_exec, 'amostras.csv'), 'w');
fprintf(fid, '%s\n', strjoin(cab, ','));
fmt = ['%s,' repmat('%.17g,', 1, size(M,2)-1) '%.17g\n'];
for i = 1:N
    fprintf(fid, fmt, execucao_id, M(i,:));
end
fclose(fid);

%% ==================== parametros.csv ====================
P = {};
P = add(P, 'dt', V.dt, 's', 'Passo de integração');
P = add(P, 'tfinal', campo(V,'tfinal'), 's', 'Tempo total simulado');
P = add(P, 'tempo_max', V.tempo_max, 's', 'Duração do ciclo da marcha de referência');
P = add(P, 'tempo_ajuste', V.tempo_ajuste, '-', 'Fator de lentidão do ciclo');
P = add(P, 'periodo_ciclo', V.tempo_max*V.tempo_ajuste, 's', 'tempo_max*tempo_ajuste');
P = add(P, 'n_pontos', V.n_pontos, 'amostras', 'Amostras por ciclo');
P = add(P, 'n_pontos_box', V.n_pontos_box, 'amostras', 'Tamanho da janela móvel');
w = campo(V,'w_db'); if numel(w) < 2, w = [NaN NaN]; end
P = add(P, 'w_db_quadril', w(1), 'rad', 'Largura da zona morta do quadril');
P = add(P, 'w_db_joelho',  w(2), 'rad', 'Largura da zona morta do joelho');
P = add(P, 'k_sup', campo(V,'k_sup'), '-', 'Ganho do torque de suporte');
kp = campo(V,'kp'); kv = campo(V,'kv');
if numel(kp) == 4, P = add(P,'kp_quadril',kp(1,1),'N.m/rad','Rigidez'); P = add(P,'kp_joelho',kp(2,2),'N.m/rad','Rigidez'); end
if numel(kv) == 4, P = add(P,'kv_quadril',kv(1,1),'N.m.s/rad','Amortecimento'); P = add(P,'kv_joelho',kv(2,2),'N.m.s/rad','Amortecimento'); end
escrever_tabela(fullfile(pasta_exec,'parametros.csv'), ...
    {'execucao_id','parametro','valor','unidade','descricao'}, P, execucao_id);

%% ==================== metricas.csv ====================
eh = (V.q_d(1,1:N) - q(1,:))*180/pi;
ek = (V.q_d(2,1:N) - q(2,:))*180/pi;
Mt = {};
Mt = add(Mt, 'rmse_quadril_ref_temporal', sqrt(mean(eh.^2)), 'graus', 'RMSE contra q_d(i)');
Mt = add(Mt, 'rmse_joelho_ref_temporal',  sqrt(mean(ek.^2)), 'graus', 'RMSE contra q_d(i)');
Mt = add(Mt, 'erro_max_quadril', max(abs(eh)), 'graus', 'Maior erro absoluto');
Mt = add(Mt, 'erro_max_joelho',  max(abs(ek)), 'graus', 'Maior erro absoluto');
Mt = add(Mt, 'tau_max_quadril', max(abs(V.tau(1,1:N))), 'N.m', 'Maior torque total');
Mt = add(Mt, 'tau_max_joelho',  max(abs(V.tau(2,1:N))), 'N.m', 'Maior torque total');
Mt = add(Mt, 'frac_ref_inicio_janela', mean(V.i_dist(1:N) == 1), '-', 'Fração com i_dist = 1');
Mt = add(Mt, 'avanco_max_amostras', max(V.i_dist(1:N)) - 1, 'amostras', 'Maior avanço da referência na janela');
if isfield(V,'eq')
    Mt = add(Mt, 'frac_dentro_tunel_sim', mean(all(V.eq(:,1:N) == 0, 1)), '-', 'Critério do sim_loop (eq = 0)');
end
if ~isempty(res)
    Mt = add(Mt, 'frac_dentro_tunel_geo', campo(res,'frac_tunel_geo'), '-', 'Túnel exato, sem janela');
    if isfield(res,'tunel_exato') && isfield(res,'tunel_uniao')
        Mt = add(Mt, 'razao_area_exato_uniao', nnz(res.tunel_exato)/nnz(res.tunel_uniao), '-', 'Área túnel exato / união dos retângulos');
    end
end
Mt = add(Mt, 'nan_ou_inf', double(any(~isfinite(q(:)))), '-', '1 se houve NaN/Inf em q');
escrever_tabela(fullfile(pasta_exec,'metricas.csv'), ...
    {'execucao_id','metrica','valor','unidade','descricao'}, Mt, execucao_id);

%% ==================== metadados.csv ====================
if exist('OCTAVE_VERSION','builtin'), amb = ['Octave ' OCTAVE_VERSION]; else, amb = ['MATLAB ' version]; end
Md = {'exp_id', exp_id; 'execucao_id', execucao_id; 'data_hora', datestr(now,'yyyy-mm-dd HH:MM:SS'); ...
      'descricao', descricao; 'ambiente', amb; 'pasta_codigo', pwd; ...
      'controlador', texto(campo(V,'cont')); 'n_amostras', num2str(N)};
fid = fopen(fullfile(pasta_exec,'metadados.csv'),'w');
fprintf(fid, 'chave,valor\n');
for k = 1:size(Md,1), fprintf(fid, '%s,"%s"\n', Md{k,1}, strrep(Md{k,2}, '"', '''')); end
fclose(fid);

%% ==================== versoes_codigo.csv ====================
arquivos = {'sim_twolink.m','sim_init_graphic.m','sim_const.m','sim_var.m','sim_traj_walking.m', ...
            'sim_loop.m','sim_graph.m','muscles_data.m','torquefn.m','pr2l.m','pr2l_est.m', ...
            'plot_tunel_janela.m','salvar_experimento.m'};
fid = fopen(fullfile(pasta_exec,'versoes_codigo.csv'),'w');
fprintf(fid, 'execucao_id,arquivo,sha256,data_modificacao\n');
for k = 1:numel(arquivos)
    caminho = which(arquivos{k});
    if isempty(caminho), continue; end
    d = dir(caminho);
    fprintf(fid, '%s,%s,%s,%s\n', execucao_id, arquivos{k}, sha256_arquivo(caminho), d.date);
end
fclose(fid);

%% ==================== dicionario_dados.csv ====================
dic = {
 'execucao_id','-','Identificador da execução (exp_id_data_hora)'
 'amostra','-','Índice i do laço (começa em 1)'
 'tempo_s','s','time(i)'
 'n_passos','-','Ciclos completados (regra do sim_loop)'
 'inicio_janela','-','k0 = i - n_passos*n_pontos (índice em q_d)'
 'i_dist','-','Posição do ponto mais próximo dentro da janela (1 a n_pontos_box+1)'
 'indice_ref','-','k0 + i_dist - 1'
 'q1_rad, q2_rad','rad','Ângulos do quadril (absoluto) e do joelho (relativo)'
 'qd1_rads, qd2_rads','rad/s','Velocidades articulares'
 'qdd1_rads2, qdd2_rads2','rad/s^2','Acelerações articulares'
 'q1/q2_ref_temporal_rad','rad','Referência temporal q_d(i)'
 'q1/q2_ref_sel_rad','rad','Referência escolhida na janela'
 'eq1_rad, eq2_rad','rad','Erro depois da zona morta (eq)'
 'd_center','-','Distância relativa ao centro do túnel'
 'tau1/2_Nm','N.m','Torque total'
 'tau_c1/2_Nm','N.m','Torque de controle (impedância + Gest)'
 'tau_sup1/2_Nm','N.m','Torque de suporte'
 'tau_m1/2_Nm','N.m','Torque muscular'
 'quadril_deg','graus','q1*180/pi + 90 (eixo dos gráficos)'
 'joelho_deg','graus','-q2*180/pi (eixo dos gráficos)'
 'S_t, S_sel','-','Fase temporal e fase selecionada (plot_tunel_janela; NaN se ausente)'
 'erro_fase','-','S_sel - S_t'};
fid = fopen(fullfile(pasta_exec,'dicionario_dados.csv'),'w');
fprintf(fid, 'coluna,unidade,descricao\n');
for k = 1:size(dic,1), fprintf(fid, '"%s",%s,"%s"\n', dic{k,:}); end
fclose(fid);

%% ==================== indice_execucoes.csv ====================
arq_ind = fullfile(pasta_bd, 'indice_execucoes.csv');
novo = ~exist(arq_ind, 'file');
fid = fopen(arq_ind, 'a');
if novo, fprintf(fid, 'execucao_id,exp_id,data_hora,descricao,ambiente,pasta\n'); end
fprintf(fid, '%s,%s,%s,"%s",%s,"%s"\n', execucao_id, exp_id, Md{3,2}, ...
        strrep(descricao,'"',''''), amb, pasta_exec);
fclose(fid);

%% ==================== Resumo ====================
fprintf('\n============================================================\n');
fprintf(' DADOS SALVOS\n');
fprintf('============================================================\n');
fprintf('Execução : %s\n', execucao_id);
fprintf('Pasta    : %s\n', pasta_exec);
fprintf('Amostras : %d\n', N);
fprintf('Arquivos : workspace.mat, amostras.csv, parametros.csv, metricas.csv,\n');
fprintf('           metadados.csv, versoes_codigo.csv, dicionario_dados.csv\n\n');

info = struct('execucao_id', execucao_id, 'pasta', pasta_exec);
end

%% ==================== Funções auxiliares ====================
function p = localizar_pasta_bd()
alvo = '04_BancodeDados';
d = pwd;
for nivel = 1:6
    c = fullfile(d, alvo);
    if exist(c, 'dir'), p = c; return; end
    pai = fileparts(d);
    if strcmp(pai, d), break; end
    d = pai;
end
error(['Pasta %s não encontrada acima de %s. ' ...
       'Informe o caminho no 4o argumento.'], alvo, pwd);
end

function v = limpar(v)
if isstruct(v)
    f = fieldnames(v);
    for k = 1:numel(f)
        x = v(1).(f{k});
        if eh_grafico(x)
            v = rmfield(v, f{k});
        elseif isstruct(x) && numel(v) == 1
            v.(f{k}) = limpar(x);
        end
    end
elseif eh_grafico(v)
    v = [];
end
end

function t = eh_grafico(x)
t = isa(x, 'matlab.graphics.Graphics') || isa(x, 'matlab.ui.Figure') || ...
    (isobject(x) && isa(x, 'handle'));
end

function x = coluna_ou_nan(V, nome, N)
if isfield(V, nome) && size(V.(nome), 2) >= N
    x = V.(nome)(:, 1:N);
else
    x = NaN(2, N);
end
end

function x = linha_ou_nan(V, nome, N)
if isfield(V, nome) && numel(V.(nome)) >= N
    x = V.(nome)(1:N);
else
    x = NaN(1, N);
end
end

function x = campo_ou_nan(s, nome, N)
if isstruct(s) && isfield(s, nome) && numel(s.(nome)) >= N
    x = s.(nome)(1:N);
else
    x = NaN(1, N);
end
end

function v = campo(s, nome)
if isstruct(s) && isfield(s, nome), v = s.(nome); else, v = NaN; end
end

function t = texto(v)
if ischar(v), t = v; else, t = ''; end
end

function L = add(L, nome, valor, unidade, descricao)
L(end+1, :) = {nome, valor, unidade, descricao};
end

function escrever_tabela(arquivo, cab, L, execucao_id)
fid = fopen(arquivo, 'w');
fprintf(fid, '%s\n', strjoin(cab, ','));
for k = 1:size(L, 1)
    fprintf(fid, '%s,%s,%.17g,%s,"%s"\n', execucao_id, L{k,1}, L{k,2}, L{k,3}, L{k,4});
end
fclose(fid);
end

function h = sha256_arquivo(caminho)
try
    fid = fopen(caminho, 'r'); b = fread(fid, Inf, '*uint8'); fclose(fid);
    md = java.security.MessageDigest.getInstance('SHA-256');
    md.update(typecast(b(:), 'int8'));
    d = typecast(md.digest(), 'uint8');
    h = lower(reshape(dec2hex(d, 2)', 1, []));
catch
    h = 'indisponivel';
end
end
