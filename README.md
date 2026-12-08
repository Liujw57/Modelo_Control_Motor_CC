# Modelo Control Motor CC
Se desea crear un modelo de controlador para la velocidad y posición
de un motor de CC en Matlab.

La comunicación entre el ordenador y el motor se realizar empleando
la placa NIDAQ USB y una libreria proporcionada por la
Universidad Politécnica de Valencia. [<sup>1</sup>]()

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

Como explicado en [Ensayo de velocidad](###Ensayo-de-velocidad)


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

