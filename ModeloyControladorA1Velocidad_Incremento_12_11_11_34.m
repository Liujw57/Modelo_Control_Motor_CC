% Lee las 4 columnas del archivo.

Raw = readmatrix('Velocidad_Incremento_1102.txt');
Tiempo=Raw(:,1);
Referencia=Raw(:,2);
Control=Raw(:,3);
Lectura=Raw(:,4);
Muestras=size(Raw,1);
SegundosEnsayo=20; %Meter a mano los segundos que tiene el ensayo
MuestrasPorSegundo=Muestras/SegundosEnsayo

% Recorta los 2 s iniciales y finales (reposo).
iIni = round(2 * MuestrasPorSegundo) + 1;
iFin = round(18 * MuestrasPorSegundo);

TiempoRec = Tiempo(iIni:iFin);
LecturaRec = Lectura(iIni:iFin);
ControlRec = Control(iIni:iFin);
ReferenciaRec = Referencia(iIni:iFin);

% Detectar cambios de escalón en la referencia (ReferenciaRec).
umbral = 0.01 * (max(ReferenciaRec) - min(ReferenciaRec));
idxCambios = find(abs(diff(ReferenciaRec)) > umbral) + 1;
idxCambios = [1; idxCambios; numel(ReferenciaRec)];

disp(idxCambios.')
disp(numel(idxCambios) - 1)

% Para cada cambio:
% estima el valor inicial y final de la salida,
% calcula la ganancia K,
% busca el instante en que la salida alcanza el 63%,
% guarda ese tiempo como tau.

nTramos = numel(idxCambios) - 1;
tau = NaN(numel(idxCambios),1);
K = NaN(numel(idxCambios),1);

nVentana = max(3, round(0.2 * MuestrasPorSegundo));

for k = 2:numel(idxCambios)-1
    iStep = idxCambios(k);

    % Últimos puntos del tramo anterior
    iPrev2K = iStep - 1;
    iPrev1K = max(idxCambios(k-1), iPrev2K - nVentana + 1);

    % Últimos puntos del tramo actual, justo antes del siguiente salto
    iPost2K = idxCambios(k+1) - 1;
    iPost1K = max(iStep, iPost2K - nVentana + 1);

    if iPrev1K > iPrev2K || iPost1K > iPost2K
        continue
    end

    y0K = median(LecturaRec(iPrev1K:iPrev2K));
    y1K = median(LecturaRec(iPost1K:iPost2K));

    u0K = median(ControlRec(iPrev1K:iPrev2K));
    u1K = median(ControlRec(iPost1K:iPost2K));

    dyK = y1K - y0K;
    duK = u1K - u0K;

    if abs(dyK) < eps || abs(duK) < eps
        continue
    end
    
    K(k) = dyK / duK

    % tau se queda como estaba
    objetivo = y0K + 0.63 * dyK;
    iTauFin = min(iStep + round(2 * nVentana), numel(LecturaRec));
    tramo = LecturaRec(iStep:iTauFin);

    if dyK > 0
        idxRel = find(tramo >= objetivo, 1, 'first');
    else
        idxRel = find(tramo <= objetivo, 1, 'first');
    end

    if isempty(idxRel)
        continue
    end

    idxTau = iStep + idxRel - 1;
    tau(k) = TiempoRec(idxTau) - TiempoRec(iStep);
end

% tauMedia y KMedia
tauVal = tau(isfinite(tau));
KVal = K(isfinite(K));

if isempty(tauVal) || isempty(KVal)
    error('No hay tramos válidos.');
end

tauMedia = mean(tauVal);
KMedia = median(KVal);

% Construye la función de transferencia:
Gs = tf(KMedia, [tauMedia 1]);
disp(Gs)

disp(tauVal)
disp(tauMedia)
disp(KVal)
disp(KMedia)

uRec = ControlRec - ControlRec(1);
Ts = mean(diff(TiempoRec), 'omitnan');
tRec = (0:numel(TiempoRec)-1)' * Ts;

% ...
yModel = lsim(Gs, uRec, tRec) + LecturaRec(1);

figure

subplot(2,1,1)
plot(TiempoRec, LecturaRec, 'b', 'LineWidth', 1.2)
hold on
plot(TiempoRec, yModel, 'r--', 'LineWidth', 1.2)
hold off
grid on
xlabel('Tiempo')
ylabel('Lectura')
legend('Medida', 'Modelo')
xlim([0 max(TiempoRec)])
ylim([0 max([LecturaRec; yModel])])

subplot(2,1,2)
plot(TiempoRec, ControlRec, 'k', 'LineWidth', 1.2)
grid on
xlabel('Tiempo')
ylabel('Control')
xlim([0 max(TiempoRec)])
ylim([0 max(ControlRec)])


%% Modelo

s=tf('s');
G= tf(KMedia, [tauMedia 1]);
t = 0:0.001:41.5;
u = zeros(size(t));

u(t >= 2  & t < 9.5)  = 2;
u(t >= 9.5 & t < 17)   = 5;
u(t >= 17  & t < 24.5) = 8;
u(t >= 24.5 & t < 32)  = 5;
u(t >= 32  & t < 39.5) = 2;

y = lsim(G, u, t);

figure
plot(t, y, 'r', 'LineWidth', 1.2)
grid on
xlabel('Tiempo')
ylabel('Salida')
hold on
plot(t, u, 'k--')
legend('Modelo', 'Entrada')
hold off

%% Diseño controlador
%Controlador sin error permanente
%K=0.0051

%Controlador con error permanente 0
%Zero=-2.468
%KT=1.238
%Kp=1.698
s=tf('s');
Ge=(0.7293*(s+2.468))/(s*(0.771*s+1))
rltool(G)

%ISA (PI) 
%Kc=Kp
Kc=1.698;
%Ti=1/-Zero
Ti=1/2.468;