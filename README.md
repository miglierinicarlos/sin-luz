# Sin Luz — v1.1
Prototipo original de plataformas 2D · Godot 4.8 · GDScript

## Ejecutar
Importar project.godot desde el administrador de proyectos de Godot y pulsar F5.

- ← / →: caminar.
- Espacio: saltar.
- X: usar la llave inglesa frente al personaje para desactivar robots.
- F: encender o apagar la linterna.
- E: interactuar con el generador, la puerta, los relés o el panel, si estás cerca.
- R: volver al punto de inicio solamente si estás apoyado en el suelo, conservando vida y fusibles.
- M: silenciar o reactivar todos los sonidos.
- Esc: abrir/cerrar la pausa; desde allí podés configurar el volumen o volver al menú.
- F8 y luego F5 desde el editor: reiniciar toda la partida.

## Misión
Recuperar tres fusibles, llegar al generador y presionar E para restaurar
la iluminación. Esperar a que las lámparas terminen de encenderse, caminar
hasta la salida y pulsar E. La puerta lleva a la sala de control, el segundo nivel.

En la sala de control hay cuatro relés apagados. Levantá la perilla de cada uno
con E; quedan encendidos. Con los cuatro en ON, acercate al panel final y presioná E para verificar
el circuito. Los peligros restantes se neutralizan al completar la misión.

En la sala de turbinas hay que tener las tres girando a la vez, pero cada una se
frena sola a los 25 segundos. Sirve cualquier orden. Al lograrlo aparece
la pantalla final.

## Combate y vida
Tres robots patrullan en los tres sectores. Se pueden evitar saltando o
desactivar con la llave inglesa (X, apuntando hacia el robot cercano).
Las tres zonas eléctricas tienen un ciclo de advertencia y descarga.
El contacto activo resta un corazón, con protección temporal de 1,1 s.
Caer en un hueco también cuesta un corazón. Al quedarse sin vida, se vuelve
al inicio con los tres corazones; los fusibles y robots desactivados se
conservan. Restaurar la energía neutraliza los peligros restantes.

## Cambios v1.1
- Escalones separados de las plataformas altas: desde cualquier punto de los tres niveles se puede volver.
- Enemigos nuevos: Correcaminos (embiste), Dron (vuela) y Lanzador (tira tuercas).
- Nueva imagen en la pantalla final.
- Cuarteto original en 8 bits en el nivel 3 y el final; el resto sigue con la música tranquila.

## Cambios v1.0
- Controles táctiles: aparecen solos en celulares o al tocar la pantalla.
- Botón Saltar en la intro. Exportación web (preset Web).

## Cambios v0.9
- Intro ilustrada: un estudiante de ingeniería cordobés se queda sin luz (Esc la saltea).
- Nivel 2 simplificado: levantar la perilla de los cuatro relés, sin compuertas lógicas.
- Nivel 3: sala de turbinas contra el tiempo.
- Carteles de EPAC, empresa ficticia con logo propio, en la intro y los tres niveles.

## Cambios v0.8
- Condiciones del nivel 2 en lenguaje claro, siempre visibles y con su estado.
- Los relés empiezan en A=0, B=0, C=1: tocar los tres ya no resuelve el circuito.
- El objetivo del nivel 1 indica ir a la salida después de activar el generador.
- El pie de pantalla explica que X golpea robots; el menú presenta la historia.
- Pantalla final con opciones para volver al menú o jugar de nuevo.
- Música original en bucle, con volumen propio en Configuración.

## Cambios v0.7
- Técnico original rediseñado en pixel art con 15 poses: dos de reposo,
  ocho de marcha, dos de salto/caída y tres de ataque con la llave.
- Arquitectura, tuberías, motores, válvulas, consolas y rejillas renovados.
- Dos capas de fondo con efecto parallax, polvo, vapor, luces de estado
  intermitentes suaves y partículas al caminar o aterrizar.
- Fundidos de entrada al iniciar o cambiar de escena (no bloquean controles).
- Ambiente de ventilación original en bucle, junto con la maquinaria;
  conserva el control de volumen Ambiente.
- La secuencia de encendido de las lámparas respeta la pausa.
- Las dos misiones, mapas físicos, controles, vida y enemigos permanecen.
- Todavía no hay nuevas misiones, guardado ni exportación independiente.

## Cambios v0.6
- Menú inicial original, con Jugar, Configuración y Salir.
- Pausa con Esc en ambos niveles, y confirmación antes de abandonar la partida.
- Volumen independiente para audio general, efectos y maquinaria.
  Las preferencias se conservan en user://ajustes.cfg al ejecutar con interfaz gráfica.
- Segunda misión completa: tres relés, operadores XOR y AND, panel de verificación,
  plataformas, robots y descargas, con gráficos originales.
- Se conserva el comportamiento de la primera misión y las reglas de v0.5.1.
- No hay guardado de progreso ni exportables independientes todavía.

## Cambios v0.5.1
- Robots 02 y 03 reubicados a (1060, 516) y (1870, 516) respectivamente:
  ahora se puede acceder a ellos caminando desde ambos lados.
- R funciona solo cuando el jugador está sobre el suelo: no evita la penalización por caer.
- Efectos sonoros con hasta +6 dB de ganancia respecto a v0.5, limitados a +3 dB
  de volumen por reproductor. Ambiente de maquinaria de -15 a -6 dB.
- Se mantiene la decisión de conservar fusibles y recuperar corazones tras la derrota.
- Nueva prueba automatizada de accesibilidad de los tres robots y control R.

## Cambios v0.5
- Tres corazones y daño por contacto/caída; HUD de vida.
- Robots patrulleros y defensa con animación de llave inglesa.
- Descargas intermitentes con aviso visual.
- Ocho efectos sonoros originales sintetizados, sin música.
- Salida bloqueada hasta restaurar la energía y nuevo escenario de control.
- Conservación de las ocho lámparas en cascada, paredes y misión de v0.4.1.

## Estructura
- jugador.tscn / jugador.gd: movimiento, salto, cámara, vida, herramienta, linterna.
- nivel_01.tscn / nivel.gd: central eléctrica, misión y HUD.
- fusible.tscn / fusible.gd: objetos coleccionables.
- robot.tscn / robot.gd: patrullas y daño de contacto.
- robot_rapido, robot_dron, robot_lanzador, tuerca: enemigos nuevos (heredan de robot.gd).
- descarga.tscn / descarga.gd: peligro eléctrico temporal.
- puerta.tscn / puerta.gd: salida desbloqueable.
- nivel_02.tscn / nivel_02.gd: sala de control y segunda misión.
- rele.tscn / rele.gd: relés interactivos.
- menu.tscn, pausa.tscn, ajustes_panel.tscn: interfaz.
- ajustes.gd: buses y persistencia de las preferencias de audio.
- intro.tscn / intro.gd: historia inicial.
- nivel_03.tscn / nivel_03.gd, turbina.tscn / turbina.gd: sala de turbinas.
- final.tscn / final.gd: pantalla final.
- tactil.gd: controles táctiles (autoload).
- musica.gd: música de fondo (autoload).
- sonido.gd y assets/audio/: efectos sonoros y ambiente de maquinaria.
- decoracion.gd / transicion.gd: parallax, partículas y fundidos visuales.
- assets/: gráficos originales en PNG.
- tests/: pruebas automatizadas.

## Pruebas
Desde la carpeta del proyecto, con Godot disponible en el PATH:

    godot --headless --editor --import --quit
    godot --headless --script res://tests/prueba_fisica.gd
    godot --headless --script res://tests/prueba_mision.gd
    godot --headless --script res://tests/prueba_combate.gd
    godot --headless --script res://tests/prueba_alcance.gd
    godot --headless --script res://tests/prueba_interfaz.gd
    godot --headless --script res://tests/prueba_control.gd
    godot --headless --script res://tests/prueba_visual.gd
    godot --headless --fixed-fps 60 --script res://tests/prueba_turbinas.gd
    godot --headless --script res://tests/prueba_tactil.gd
    godot --headless --fixed-fps 60 --script res://tests/prueba_vuelta.gd
    godot --headless --fixed-fps 60 --script res://tests/prueba_enemigos.gd

La reproducción de audio se omite intencionalmente al ejecutar Godot en
modo headless; la prueba verifica que los WAV se importan y tienen
duración válida. La experiencia audiovisual y la persistencia entre sesiones gráficas se deben probar en el editor.
