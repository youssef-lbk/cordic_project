clc; clear; close all;

% ===================== Données XOR =====================
N = 500;

X = randi([0 1], N, 2);
Y_logic = xor(X(:,1), X(:,2));
Y = 2*Y_logic - 1;

% ===================== Fonctions =====================
tanh_act  = @(x) tanh(x);
dtanh_act = @(y) 1 - y.^2;

% ===================== Initialisation =====================
rng(1)

% poids entrée -> couche cachée
w11 = 0.3*randn; w12 = 0.3*randn;
w21 = 0.3*randn; w22 = 0.3*randn;
w31 = 0.3*randn; w32 = 0.3*randn;
w41 = 0.3*randn; w42 = 0.3*randn;

% biais couche cachée
b1 = 0; b2 = 0; b3 = 0; b4 = 0;

% poids couche cachée -> sortie
v1 = 0.3*randn;
v2 = 0.3*randn;
v3 = 0.3*randn;
v4 = 0.3*randn;

% biais sortie
b5 = 0;

eta = 0.005;
epochs = 7000;

% ===================== Stockage historique =====================

W_hist = zeros(epochs,12);
B_hist = zeros(epochs,5);

% ===================== Apprentissage =====================

for ep = 1:epochs
    
    for i = 1:N
        
        x1 = X(i,1);
        x2 = X(i,2);
        y  = Y(i);
        
        % ========= FORWARD =========
       
        z1 = x1*w11 + x2*w12 + b1;
        z2 = x1*w21 + x2*w22 + b2;
        z3 = x1*w31 + x2*w32 + b3;
        z4 = x1*w41 + x2*w42 + b4;
        
        a1 = tanh_act(z1);
        a2 = tanh_act(z2);
        a3 = tanh_act(z3);
        a4 = tanh_act(z4);
        
        z5 = a1*v1 + a2*v2 + a3*v3 + a4*v4 + b5;
        y_pred = tanh_act(z5);
        
        % ========= BACKPROP =========
        
        dz5 = (y_pred - y) * dtanh_act(y_pred);
        
        dv1 = a1 * dz5;
        dv2 = a2 * dz5;
        dv3 = a3 * dz5;
        dv4 = a4 * dz5;
        db5 = dz5;
        
        dz1 = v1 * dz5 * dtanh_act(a1);
        dz2 = v2 * dz5 * dtanh_act(a2);
        dz3 = v3 * dz5 * dtanh_act(a3);
        dz4 = v4 * dz5 * dtanh_act(a4);
        
        dw11 = x1 * dz1;
        dw12 = x2 * dz1;
        
        dw21 = x1 * dz2;
        dw22 = x2 * dz2;
        
        dw31 = x1 * dz3;
        dw32 = x2 * dz3;
        
        dw41 = x1 * dz4;
        dw42 = x2 * dz4;
        
        db1 = dz1;
        db2 = dz2;
        db3 = dz3;
        db4 = dz4;
        
        % ========= UPDATE =========
        
        v1 = v1 - eta*dv1;
        v2 = v2 - eta*dv2;
        v3 = v3 - eta*dv3;
        v4 = v4 - eta*dv4;
        b5 = b5 - eta*db5;
        
        w11 = w11 - eta*dw11;
        w12 = w12 - eta*dw12;
        
        w21 = w21 - eta*dw21;
        w22 = w22 - eta*dw22;
        
        w31 = w31 - eta*dw31;
        w32 = w32 - eta*dw32;
        
        w41 = w41 - eta*dw41;
        w42 = w42 - eta*dw42;
        
        b1 = b1 - eta*db1;
        b2 = b2 - eta*db2;
        b3 = b3 - eta*db3;
        b4 = b4 - eta*db4;
        
    end
    
    % ========= Stockage historique =========
    
    W_hist(ep,:) = [w11 w12 w21 w22 w31 w32 w41 w42 v1 v2 v3 v4];
    B_hist(ep,:) = [b1 b2 b3 b4 b5];
    
end

% ===================== Test final =====================

Y_pred_test = zeros(N,1);

for i = 1:N
    
    x1 = X(i,1);
    x2 = X(i,2);
    
    a1 = tanh_act(x1*w11 + x2*w12 + b1);
    a2 = tanh_act(x1*w21 + x2*w22 + b2);
    a3 = tanh_act(x1*w31 + x2*w32 + b3);
    a4 = tanh_act(x1*w41 + x2*w42 + b4);
    
    y_pred = tanh_act(a1*v1 + a2*v2 + a3*v3 + a4*v4 + b5);
    
    Y_pred_test(i) = y_pred;
    
end

disp('Résultat final :')
disp([X Y Y_pred_test])

% ===================== Courbe évolution des poids =====================

figure

subplot(2,1,1)
plot(W_hist,'LineWidth',1.5)
title('Evolution des poids')
ylabel('Poids')
grid on

subplot(2,1,2)
plot(B_hist,'LineWidth',1.5)
title('Evolution des biais')
ylabel('Biais')
xlabel('Epoch')
grid on

% ===================== Frontière de décision =====================

figure; hold on; grid on

plot(X(Y==-1,1),X(Y==-1,2),'ro','LineWidth',2)
plot(X(Y==1,1),X(Y==1,2),'bx','LineWidth',2)

[x1g,x2g] = meshgrid(linspace(-0.5,1.5,200));

Yg = zeros(size(x1g));

for i = 1:numel(x1g)
    
    x1 = x1g(i);
    x2 = x2g(i);
    
    a1 = tanh_act(x1*w11 + x2*w12 + b1);
    a2 = tanh_act(x1*w21 + x2*w22 + b2);
    a3 = tanh_act(x1*w31 + x2*w32 + b3);
    a4 = tanh_act(x1*w41 + x2*w42 + b4);
    
    Yg(i) = tanh_act(a1*v1 + a2*v2 + a3*v3 + a4*v4 + b5);
    
end

contour(x1g,x2g,Yg,[0 0],'k','LineWidth',3)

xlabel('x1')
ylabel('x2')
title('XOR - Frontiere de decision du reseau')
legend('Classe -1','Classe +1','Frontiere')

axis([-0.5 1.5 -0.5 1.5])

hold off