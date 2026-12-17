function pp = spline_periodica(t, y)
% Spline cubica interpoladora periodica: passa por todos os pontos e tem
% posicao, velocidade e aceleracao continuas na emenda do ciclo (C2).
% Exige y(end) == y(1). Base MATLAB (nao precisa de toolbox).
t = t(:)'; y = y(:)';
if abs(y(end) - y(1)) > 1e-12, error('spline_periodica: y(end) deve ser igual a y(1)'); end
n = numel(t) - 1;   h = diff(t);
A = zeros(n); b = zeros(n,1);
for i = 1:n                       % sistema ciclico das segundas derivadas M
    im = mod(i-2, n) + 1;  ip = mod(i, n) + 1;
    A(i, im) = A(i, im) + h(im);
    A(i, i)  = A(i, i)  + 2*(h(im) + h(i));
    A(i, ip) = A(i, ip) + h(i);
    b(i) = 6*((y(i+1) - y(i))/h(i) - (y(i) - y(im))/h(im));
end
M = A\b;  M = [M; M(1)]';
c0 = y(1:n);
c1 = (y(2:end) - y(1:n))./h - h.*(2*M(1:n) + M(2:end))/6;
c2 = M(1:n)/2;
c3 = (M(2:end) - M(1:n))./(6*h);
pp = mkpp(t, [c3(:) c2(:) c1(:) c0(:)]);
end
