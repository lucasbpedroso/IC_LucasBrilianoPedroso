function y = fourier_val(c, w0, t)
% Avalia a serie de Fourier c = [a0; a1; b1; a2; b2; ...] nos instantes t.
K = (numel(c) - 1)/2;
y = c(1)*ones(size(t));
for k = 1:K
    y = y + c(2*k)*cos(k*w0*t) + c(2*k+1)*sin(k*w0*t);
end
end
