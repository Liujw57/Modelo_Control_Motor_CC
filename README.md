# Modelo Control Motor CC
Se desea crear un modelo de controlador para la velocidad y posición
de un motor de CC en Matlab.

La comunicación entre el ordenador y el motor se realizar empleando
la placa NIDAQ USB y una libreria proporcionada por la
Universidad Politécnica de Valencia. [<sup>1</sup>](https://www.upv.es/estudios/master/muimeca/)

El objetivo básico es que cumpla con las siguientes especificaciones:
- Tiempo de establecimiento ≤ 3s (t<sub>e</sub> ≤ 3s)
- Sobre oscilación ≤ 4.3% (δ ≤ 4.3%)
- Error nulo ante referencia escalón (e<sub>p</sub> = 0)

## Modelado e identificación del motor

Mediante el uso de la función personalizada [`Ensayos(n)`]() siendo
n el tipo de ensayo, se realizan 3 ensayos:

### Ensayo de velocidad 
<p align="center"> <img src="img/V_ESC.png" alt="Valor del ensayo de velocidad"
style="
    max-height:300px;
    width:auto;">
</p>

En el ensayo se la aplica, partiendo de un tiempo de reposo, una tensión proporcional a una velocidad determinada. En este caso, de incremento de velocidad, se le incrementa la tensión 3V en cada incremento y reducen otros 3V en cada disminución. Luego se obtienen los valores de cada step en el ensayo.

Aún que la gráfica se muestre con curvas, se trata de un sistema de primer orden ya que son saltos simples pero el sistema presenta una curva de estabilización en un tiempo determinado. Para la obtención de los datos simplemente se han contemplado 4 datos ordenados en una matriz: El tiempo de ensayo, la referencia de voltaje, el valor en el control (el motor) y la lectura que tenemos.
La función de transferencia queda definida por:

$$G(s) = \frac{\Delta Y(s)}{\Delta U(s)} = \frac{K}{1 + \tau s}$$

Donde los parámetros que caracterizan cada tramo de la respuesta del sistema son:

* **Ganancia estática ($K$):** Representa la relación entre el incremento de la salida en régimen permanente y el incremento aplicado en la entrada ($K = \frac{\Delta y}{\Delta u}$). Para calcularla en cada salto se mide el valor inicial y final tanto de la señal de entrada ($\Delta u = u_{fin} - u_{ini}$) como de la variable de salida ($\Delta y = y_{fin} - y_{ini}$).
* **Constante de tiempo ($\tau$):** Indica la rapidez de respuesta del sistema ante el cambio en la entrada. Se define como el tiempo que tarda la variable de salida $y(t)$ en alcanzar el 63% de su incremento total (0.63% \cdot \Delta y) tomando como origen de tiempos el instante exacto en el que se produce el escalón en la entrada.

A partir de esta base teórica, el procedimiento seguido para extraer los valores experimentales de cada escalón y obtener los parámetros medios ($\bar{K}$ y $\bar{\tau}$) ha sido el siguiente:
Además de ignorar los tiempos de reposo inicial y final del ensayo, también se han ignorado los tiempos de estabilización a la hora de obtener la K. Esto se debe a que K representa la referencia estática y no el transitorio entre incrementos.Así que, después de haber definido la cantidad de incrementos o disminuciones que hay en el ensayo, se ha establecido un umbral de diferencia entre cada muestra para saber cuando empieza a ser estable y, ahí obtener todos los valores de la ganancia estática por la relacion ($K = \frac{\Delta y}{\Delta u}$). 
Respecto a Tau, es basicamente el tiempo en el que el salto ha llegado al 63 % del final. Por lo que se ha hecho una media de todos los Tau del ensayo, así como las K para sacar la función de transferencia.

Las medias resultantes son 0.7710 para tau y 0.7293 para K. Por lo que la función de transferencia es de:
$$G(s) = \frac{0.7293}{1 + 0.7710 s}$$

Con la función de transferencia, se han asignado los mismos valores de tiempo y ensayo para comprobar que el modelo se comporta de manera equivalente al motor. A modo comparativo, este es el funcionamiento del modelo respecto al motor:

<p align="center"> <img src="Velocidad_RealVSModelo.png" alt="Comportamiento del motor vs Modelo"
style="
    max-height:300px;
    width:auto;">
</p>



### Ensayo de posición en bucle abierto
<p align="center"> <img src="img/P_BA.png" alt="Valor del ensayo de posición BA"
style="
    max-height:300px;
    width:auto;">
</p>

En el ensayo se aplica una señal de 2V al motor y se obtiende los valores de
la posición.

De la gráfica Posición BA podemos deducir que el comportamiento es de un
sistema de 1º orden con integrador que se puede aproximar mediante la función de transferencia:

$$
\frac{\Delta Y(s)}{\Delta U(s)} = G(s) =
\frac{K}{s(1+\tau s)}
$$

Por lo que se debe determinar:\
La ganancia $K$ siendo la pendiente de la posición respecto del tiempo ante
el cambio de la señal de control.\
Y la constante de tiempo $\tau$, que representa el tiempo que requiere el sistema
desde que se le proporciona la señar de acción hasta llegar al equilibrio.

De la gráfica Posición BA se obtienen 3 puntos representativos para
el calculo del sistema:\
P<sub>0</sub> = (2.23232, -2.5901) \
P<sub>1</sub> = (3.39392, -6.76969) \
P<sub>2</sub> = (3.55396, -8.42683) \
El punto P<sub>0</sub> corresponde al valor de la posición cuando se aplica
la señal de control. Y los puntos P<sub>1</sub>, P<sub>2</sub> son puntos
arbitrarios del sistema en estado estable.

Para determinar $K$ siendo este la pendiente respecto de la señar de control
,primero se calcula la pendiente $m$:

$$
m = \frac{Y_2 - Y_1}{X_2 - X_1} \Rightarrow
m = \frac{-8.42683 - (-6.76969)}{3.55396 - 3.39392} \Rightarrow
\underline{m = -10.3545}
$$

Sabiendo que $m = -10.3545$, y la señal de control es $U = 2$, $K$ es:

$$
K = \frac{m}{\Delta U} \Rightarrow
K = \frac{-10.3545}{2} \Rightarrow
\boxed{K = -5.177}
$$

Para determinar la constante de tiempo $\tau$, primero debemos obtener la ecuación
de la recta equilibrio $Eq(x)$:

$$
Eq(x) = m(x - X_1) + Y_1 \Rightarrow Eq(x) = -10.3545(x - 3.39392) - 6.76969
\Rightarrow \\ \Rightarrow Eq(x) = -10.3545x + 28,37265
$$

Dado $Eq(x)$ podemos calcular el punto donde la recta equilibrio cruza el eje X, $Eq(x) = 0$:

$$
Eq(x) = 0 \Rightarrow 0 = -10.3545x + 28,37265 \Rightarrow x = \frac{-28.37265}{-10.3545} \Rightarrow
\\ \Rightarrow x = 2,7401
$$

Sabiendo que la señal de control se activó en el instante 2.23232, podemos determinar
que:

$$
\tau = Eq_0 - X_0 \Rightarrow \tau = 2.7401 - 2.2323 \Rightarrow \tau = 0.5078
$$

Siendo la función de transferencia que modela el comportamiento del sistema:

$$
G(s) = - \frac{5.177}{s(1+0.5078s)}
$$

Simulando la respuesta del modelo frente a un escalon de 2 unidades podemos comprobar
que la respuesta simulada se asemeja a la real:

<p align="center"> <img src="img/FT_BA.png" alt="Comparación Modelo BA - Real"
style="
    max-height:200px;
    width:auto;">
</p>

### Ensayo de posición en bucle cerrado

Para el ensayo de bucle cerrado, se establece un valor objetivo, y mediante un
controlador P, se alcanza el objetivo con un comportamiento subamortiguado.

<p align="center"> <img src="img/FT_BC.png" alt="Valor del ensayo de posición BC"
style="
    max-height:300px;
    width:auto;">
</p>

El comportamiento corresponde a un sistema de 2º orden subamortiguado.
La formual del modelo es:

$$
\frac{\Delta Y(s)}{\Delta U(s)} = G(s) =
\frac{{K\omega_n}^2}{s^2+2\xi\omega_ns+{\omega_n}^2}
$$

Los parametros a identificar son:

$K$, Ganacia estática:

Es la tasa de incremento de la salida por el incremento
de la señar de control:

$$
K = \frac{\Delta y}{\Delta u} \Rightarrow K = \frac{y_{fin} - y_{ini}}{u_{fin} - u_{ini}}
$$

$$
K = \frac{5.1423 - (-0.4262)}{5 - 0} \Rightarrow K = 1.1137
$$

$\xi$, Coeficiente de amortiguación.

$$
\xi = \sqrt{\frac{\ln^2{\delta}}{\ln^2{\delta} + \pi ^2}}
$$

Para determinar $\xi$ es necesario conocer la sobreoscilación $\delta$:

$$
\delta = \frac{y_{max} - y_{fin}}{\Delta y}
$$

$$
\delta = \frac{9.0808 - 5.1423}{9.0808 - (-0.4262)} \Rightarrow \delta = 0.7073
$$

$$
\xi = \sqrt{\frac{\ln^2{0.7073}}{\ln^2{0.7073} + \pi ^2}} \Rightarrow \xi = 0.1096
$$

$\omega$, Pulsación natural.

$$
\omega_n = \frac{2\pi}{t_p \sqrt{1 - \xi^2}}
$$

$$
\omega_n = \frac{2\pi}{2.0843 \sqrt{1 - 0.1096^2}} \Rightarrow \omega_n = 3.0328
$$

Conociendo los parámetros, el modelo del sistema es:

$$
G(s) = \frac{10.24}{s^2 + 0.6646s + 9.198}
$$

El sistema está constituido por el motor y el controlador P, por lo que se debe aislar el motor:

$$
G(s) = \frac{Kc G_m(s)}{1+Kc G_m(s)}
$$

Sabiendo que $G_m(s)$ es un sistema de 2º orden con forma $\frac{K}{as^2 + bs + c}$.
simplificando la formula anterior obtenemos la igualdad entre el sistema medido $G(s)$ y
el motor $G_m(s)$:

$$
\frac{K'}{a's^2 + b's + c'} = \frac{KcK}{as^2 + bs + (c+KcK)}
$$

Despejando los términos:

$$
K = \frac{K'}{Kc}
$$
$$
a = a'
$$
$$
b = b'
$$
$$
c = c' - KcK
$$

Siendo el modelo que simula el comportamiento del motor:

$$
Gm(s) = \frac{6.827}{s^2 + 0.6646s - 1.042}
$$

## Elección de modelo

### Modelo de velocidad

Como explicado en [Ensayo de velocidad](#ensayo-de-velocidad) el modelo correspondiente
a la velocidad es:

$$
G_v(s) = \frac{0.7293}{1 + 0.7710 s}
$$

### Modelo de posición

Al describir el comportamiento de la posición tanto en bucle cerrado como en bucle
abierto, se simulará en Matlab[<sup>2</sup>](/lib/plotTF.m) para determinar el modelo con mejor comportamiento tanto
en bucle cerrado como en bucle abierto:

<p align="center"> <img src="img/Pos_BC_BA.png" alt="Comportamiento del motor"
style="
    max-height:300px;
    width:auto;">
</p>

En el caso de bucle cerrado, al aplicar el controlador P a ambos modelos, el modelo de BA
no presenta un comportamiento subamortiguado pudiendo deberse al controlador por lo que
la simulación no es concluyente

Comparando en el caso de BA, el modelo del motor obtenido del ensayo de BC posee un
comportamiento más cercano a los obtenidos empiricamente, por lo que el modelo que
mejor define el comportamiento de la posición es:

$$
G_p(s) = \frac{6.827}{s^2 + 0.6646s - 1.042}
$$


## Diseño de controlador

### Diseño de controlador de velocidad
Tras comprobar que el modelo se comporta de manera correspondiente al motor en las simulaciones, se ha hecho a mano un cálculo orientativo para los valores del control PI, obteniendo un comportamiento con mayor sobreoscilación que la solicitada:

<p align="center"> <img src="img/test_v_PI_mano.png" alt="Comportamiento del motor con PI inicial"
style="
    max-height:300px;
    width:auto;">
</p>

Luego, se ha acabado de afinar este con la función rltool de matlab, añadiento un integrador y un solo 0. Para el cálculo, la sobrescilación requerida era de 4.3% del punto de referencia y un tiempo de estabilización de 3 segundos o menos, todo ello con un error en régimen permanente de cero.

<p align="center"> <img src="img/Rltool_ajuste_Velocidad.png" alt="Gráfico polos y ceros PI Velocidad"
style="
    max-height:300px;
    width:auto;">
</p>

Después de haber ido afinando el lugar del cero para el controlador PI y habiendo probado con diferentes lugares de las raíces. La función del controlador obtenida es de: 

$$\frac{2.77 * (s + 1.25)}{s}$$

Cuyo formato ISA es (kp=2.77,Ti=0.8):

$$\frac{2.77 * (s + (1/0.8)}{s}$$

Después, se ha ido probando con diferentes valores que no sobreoscila más de un 4.3% con los límites gráficos y el tiempo de oscilación siempre es menor o igual a 3 segundos. Además, se comporta de manera correcta ante perturbaciones:

<p align="center"> <img src="img/test_v_2.77_0.8_0.png" alt="Comportamiento del motor"
style="
    max-height:300px;
    width:auto;">
</p>

### Diseño de controlador de posición

Se debe diseñar un controlador para el modelo $G_p(s) = \frac{6.827}{s^2 + 0.6646s - 1.042}$
que cumpla los requisitos: $t_e \leq 3s$; $\delta \leq 4.3%$; $e_p = 0$.

Visualizando el lugar de las raíces:

<p align="center"> <img src="img/Ctrl_P_1.png" alt="Comportamiento del motor"
style="
    max-height:300px;
    width:auto;">
</p>

Al ser uno de los $e_p = 0$ uno de los requisitos, el controlador debe ser un PID,
por lo que se debe añadir un integrador y dos ceros.

La posición de los ceros se escoge para que el lugar de las raíces pase por el punto
donde se intersecta la restricción de tiempo y la restricción de sobreoscilación.
$(-\frac{4}{3}, \frac{4}{3})$.

Mediante el criterio del argumento y superponiendo los ceros, obtenemos que la posición
del cero es 1.21

Y mediante el criterio del módulo, obtenemos la ganancia $K = 0.51$

<p align="center"> <img src="img/Ctrl_P_2.png" alt="Comportamiento del motor"
style="
    max-height:300px;
    width:auto;">
</p>

Siendo el controlador $PID_{v1} = \frac{0.51 (s+1.21)^2}{s}$

El controlador se debe cambiar a formato ISA ([Anexo A](#Anexo-A)), obteniendo los valores:
$K_c = 1.23$, $T_i = 1.653$, $T_d = 0.413$

Al controlar la posición del motor mediante el controlador observamos que el tiempo
de establecimiento y la sobreoscilación está por encima de las escificaciones.

Por lo que se desplazan los ceros hacia la izquierda para reducir el tiempo de
establecimiento, y aumentar la ganancia para reducir la sobreoscilación.

Mediante el ojo de buen cubero, se obtiene el controlador
$PID_{v2} = \frac{1.266 (s+1.4)^2}{s}$, con los valores $K_c = 3.54$, $T_i = 1.4286$, $T_d = 0.3571$

<p align="center"> <img src="img/Ctrl_P_3.png" alt="Comportamiento del motor"
style="
    max-height:300px;
    width:auto;">
</p>

Aplicando el controlador al motor:

<p align="center"> <img src="img/Test_P_-17_0.48_0.12.png" alt="Comportamiento del motor"
style="
    max-height:300px;
    width:auto;">
</p>

Observamos que el comportamiento ante cambio de referencia (instantes desde 0 hasta 2s)
y ante perturbación (segundos 4 y 8) el sistema cumple con los requisitos establecidos.

## Solución

### Velocidad

Para controlar la velocidad del motor, se simular con el modelo

$$
G_v(s) = \frac{0.7293}{1 + 0.7710 s}
$$ 

Se aplica un controlador PI

$$
PI(s) = \frac{2.77(s+1.25)}{s}
$$

Con los valores ISA: $K_p = 2.77$, $T_i = 0.8$

### Posición

Para controlar la posición del motor, se simular con el modelo

$$
G_p(s) = \frac{6.827}{s^2 + 0.66 s - 1.04}
$$ 

Se aplica un controlador PID

$$
PID(s) = \frac{1.266(s+1.4)^2}{s}
$$

Con los valores ISA: $K_p = 3.54$, $T_i = 1.43$, $T_d = 0.36$

## Conclusión

El proyecto ha desarrollado de forma satisfactoria un controlador para
la velocidad y la posición

Se ha reforzado los conocimientos vistos en clase, permitiendo ver conceptos
abstractos como las funciones de transferencia y el efecto de los polos y ceros.

A parte de reforzar la habilidad de adaptación, ya que pese a realizar los pasos
de identificación del sistema y creación de un controlador numéricamente, se ha
tenido que adaptar de forma manual, reconociendo patrones en los efectos que tiene
varia de posicion los ceros y la ganancia.

Tambien se ha ampliado de forma extensa los conocimientos en Matlab con la creación
de funciones.

Respecto a la ejecución del proyecto inició de forma ambiciosa queriendo
implementar una función para poder identificar automáticamente el modelo,
además de trabajar de forma de forma paralela e independiente, decisiones
que nos han lastrado en cierta medida.

El empleo de GitHub para facilitar el trabajo en paralelo
ha sido un error al tener incidencias con el módulo de GitHub en Matlab,
además de no tener una metodología clara y definida para el trabajo en
paralelo.

## Anexo A

Para el cambio de formato factorizado a ISA es:

$$
K_c = K_p (z_1 + z_2)
$$

$$
T_i = \frac{z_1 + z_2}{z_1 z_2}
$$

$$
T_d = \frac{1}{z_1 + z_2}
$$


## Anexo B - Códigos

El código del proyecto se encuentran en el repositorio
[Modelo_Control_Motor_CC](https://github.com/Liujw57/Modelo_Control_Motor_CC)

Las funciones propias están en la carpeta /lib/ destacando:

### Datos de Ensayo

Al realizar los ensayos se ha establecido un formato estándarizado de guardado
que consiste en un documento .txt con 4 columnas. Tiempo, Señal Objetivo,
Señal de control, Lectura del sensor.

Se emplea la función Datos_Ensayo para recuperar los resultado de los ensayos, 
siendo el argumento de la función el número del ensayo a recuperar, en caso de no
proporncionar un argumento, devuelve una estructura con todos los ensayos.

    function [Tiempo, Ref, Control, Lectura, Nom_doc] = Datos_Ensayo(a)
    % var "a" viene determinado por el orden alfabetico de la carpeta Ensayos
        Nombre_Doc = string({dir(fullfile(pwd, "Ensayos", '*.txt'), SortOrder="natural").name});
        N_doc = numel(Nombre_Doc);
    
        if nargin < 1 || isempty(a)
            for i=1:N_doc
                Doc = fullfile(pwd, "Ensayos", Nombre_Doc(i));
                raw = readmatrix(Doc);
                Tiempo(i) = {raw(:,1)'};
                Ref(i) = {raw(:,2)'};
                Control(i) = {raw(:,3)'};
                Lectura(i) = {raw(:,4)'};
                Nom_doc(i) = {replace(extractBefore(Nombre_Doc(i), strlength(Nombre_Doc(i)) - 8), "_", " ")};
            end
        else
            Doc = fullfile(pwd, "Ensayos", Nombre_Doc(a));
            raw = readmatrix(Doc);
            Tiempo(1) = {raw(:,1)'};
            Ref(1) = {raw(:,2)'};
            Control(1) = {raw(:,3)'};
            Lectura(1) = {raw(:,4)'};
            Nom_doc(1) = {replace(extractBefore(Nombre_Doc(a), strlength(Nombre_Doc(a)) - 8), "_", " ")};
        end
    
    end
    % Hecho por humanos sin IA :)

### Ensayos PID

Una vez obtenido los valores Kc, Ti, Td, se emplea la función Ensayo_PID para
realizar un ensayo con los valores obtenidos.

Siendo el argumento, el valor objetivo, el tiempo de ensayo, y los valores de Kp, Ti, y Td

    function [Segundos, Referencia, Control, Sistema, Ctrl] = Ensayo_PID(Ref, Tiempo, Kp, Ti, Td)
    %{
    Argumentos:
    Ref = Velocidad objetivo
    Tiempo = Duración de ensayo en s
    Kp = Ganancia proporcional
    Ti = Tiempo integral
    Td = Tiempo derivativo
    Si no hay valor integral y derivativo poner 0
    %}
    
    %Validación de argumentos de func
        if nargin < 3
            error("La función requiere al menos 3 argumentos (V_obj, Duración, Kp)")
        end
        if nargin < 4 || isempty(Ti)
            Ti = 1;
        end
        if nargin < 5 || isempty(Td)
            Td = 1;
        end
    
        try
            InicializaTarjeta
        catch ME
            error(ME.message);
        end
    
    %Valor PID en Ctrl
        Ctrl = ones(1,3);
        Ctrl(1) = Kp;
        Ctrl(2) = Ti;
        Ctrl(3) = Td;
    
    %Var para ensayo
        error = zeros(1,3);
        Salida = zeros(1,2);
        time = zeros(1,2);
        Muestra = 20; %cada cuento se guardan los datos
        t_ini = milisec;
        
        for i=1:(Tiempo*1000)/Muestra
            time(1) = milisec;
    
            Lectura = AD_NIDAQ_USB();
            error(1) = Ref - Lectura;
    
            %Calculo de acción de control
            Salida(1) = Salida(2) + Ctrl(1)*(error(1) - error(2) + ((Muestra/1000) / Ctrl(2)) * error(2) + (Ctrl(3) / (Muestra/1000)) * (error(1) - 2*error(2) + error(3)));
    
            %Limitar salida
            if Salida(1) < -10
                Salida(1) = -10;
            end
            if Salida(1) > 10
                Salida(1) = 10;
            end
    
            %Apicar acción de control
            DA_NIDAQ_USB(Salida(1));
    
            %Guarda datos
            Segundos(i) = (milisec - t_ini) / 1000;
            Referencia(i)=Ref;
            Control(i)=Salida(1);
            Sistema(i)=Lectura;
      
            %Actualizar var para siguiente iteración
            error = circshift(error, 1);
            Salida = circshift(Salida, 1);
            time(2) = milisec;
    
            espera(max(0,Muestra-(time(2)-time(1))));
        end
    
        % Poner la salida a cero
        DA_NIDAQ_USB(0);
        
        %Parar las tareas
        run('PararProcesosTarjeta');
    
    end
    % Hecho por humanos sin IA :)


