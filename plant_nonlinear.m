function ds = plant_nonlinear(t, s, a1, a2, a3, b1, b2, x0, Q, K_makan)
z = s(1);  y = s(2);
P  = Q*exp(-K_makan*t);
dz = -a1*(z + x0)*y + a2*max(-z, 0) + a3*P;
dy =  b1*max(z, 0) - b2*y;
ds = [dz; dy];
end