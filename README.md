<div align="center">

# ⚡ Sin Luz

**Córdoba, una tarde de verano. Mañana tenés un parcial y se corta la luz.<br>Las cuadrillas de EPAC están todas ocupadas... así que vas a tener que arreglarla vos.**

<a href="https://miglierinicarlos.itch.io/sin-luz"><img src="docs/portada.png" alt="Portada de Sin Luz: el protagonista con casco alumbra a un robot frente al atardecer de Córdoba" width="480"></a>

### [▶ Jugar gratis en el navegador](https://miglierinicarlos.itch.io/sin-luz)

En compu con teclado, o en el celular con la pantalla horizontal.

`v1.5` · `Godot 4.8` · `GDScript`

</div>

## El juego

Plataformas 2D en pixel art con seis niveles, dos jefes, enemigos con comportamientos distintos, música original en 8 bits y humor cordobés. Total, Electrónica Digital la aprobaste... con 4.

| | |
|:---:|:---:|
| ![Escena de la intro con el protagonista frente a la central](docs/intro.png) | ![Nivel 1: la central a oscuras](docs/nivel-1.png) |
| **La intro** | **Nivel 1 · Central:** encontrá los tres fusibles |
| ![Nivel 2: sala de control con relés y un Correcaminos](docs/nivel-2.png) | ![Nivel 3: turbinas girando](docs/nivel-3.png) |
| **Nivel 2 · Control:** levantá la perilla de los cuatro relés | **Nivel 3 · Turbinas:** las tres girando a la vez, contra el tiempo |

![Nivel 4: túnel a oscuras con agua electrificada y plataformas colgantes](docs/nivel-4.png)

<p align="center"><b>Nivel 4 · Túneles:</b> solo te queda la linterna</p>

![Nivel 5: el Centinela EPAC-04 en la estación de bombeo](docs/nivel-5.png)

<p align="center"><b>Nivel 5 · Bombeo:</b> drená el agua y enfrentá al Centinela EPAC-04</p>

![Nivel 6: la Sobrecarga flota sobre el transformador del barrio](docs/nivel-6.png)

<p align="center"><b>Nivel 6 · La calle:</b> la pelea final contra la Sobrecarga</p>

El juego guarda el último nivel, cuenta tu tiempo y tus caídas, y esconde carteles en las paredes que solo se leen con la linterna.

## Controles

| Acción | Teclado | Celular |
|---|---|---|
| Caminar | Flechas ← → | Flechas en pantalla |
| Saltar | Espacio | SALTAR |
| Usar (generador, puerta, relés, panel, turbinas, interruptores, bombas, ascensor, térmicas) | E | E |
| Golpear con la llave inglesa | X | X |
| Linterna | F | F |
| Pausa y volumen | Esc | II |
| Volver al inicio del nivel | R | – |
| Silenciar | M | – |

## Enemigos y peligros

| | Qué hace | Cómo zafar |
|---|---|---|
| **Robot** | Patrulla de un lado al otro | Saltalo o pegale |
| **Correcaminos** | Si te ve, embiste más rápido de lo que corrés | Avisa con la luz: saltá a tiempo |
| **Dron** | Vuela y te sigue, subiendo y bajando | Pasá por abajo cuando sube |
| **Lanzador** | Te apunta y tira tuercas | Saltalas o rompelas con la llave |
| **Araña** | Te persigue en la oscuridad | Alumbrala: se frena, y ahí pegale |
| **Centinela EPAC-04** | Jefe blindado: embiste de punta a punta | Saltalo, dejá que choque y pegale por atrás. Tres veces |
| **Sobrecarga** | Jefe final: tira rayos y descargas por el piso | Bajá la térmica encendida y pegale mientras está aturdida. Tres veces |
| **Agua electrificada** | Quita un corazón y te devuelve al punto de control | Cortá la corriente con un interruptor o drenala con una bomba |
| **Descarga eléctrica** | Se prende y se apaga en ciclos | Esperá a que se apague |

Tenés tres corazones. Los golpes y las caídas restan uno; si te quedás sin ninguno, volvés al inicio del nivel (o al último punto de control, en los niveles 4 y 5) sin perder lo que ya hiciste (las turbinas, eso sí, siguen corriendo).

## Abrir el proyecto

1. Instalá [Godot 4.8](https://godotengine.org/download).
2. Cloná el repositorio:
   ```bash
   git clone https://github.com/miglierinicarlos/sin-luz.git
   ```
3. En Godot, **Importar** → elegí `project.godot` → **F5**.

Para generar la versión web: **Proyecto → Exportar → Web** (el preset ya está incluido).

<details>
<summary><b>Estructura del código</b></summary>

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
- nivel_04.tscn / nivel_04.gd: túneles. Usa agua.gd, interruptor, plataforma_movil, punto_control, arana y siluetas.gd.
- nivel_05.tscn / nivel_05.gd: estación de bombeo. Usa bomba, centinela, ascensor, lampara y goteo.gd.
- nivel_06.tscn / nivel_06.gd: la calle. Usa sobrecarga, termica, camioneta.gd (la despedida), rayo.gd y chispa_piso.gd.
- paseo.tscn / paseo.gd: el paseo final por Córdoba.
- partida.gd: autoload que guarda el nivel, el tiempo y las caídas.
- efectos.gd, goteo.gd y pintada.gd: vapor, chispas, goteras y mensajes ocultos.
- final.tscn / final.gd: pantalla final.
- tactil.gd: controles táctiles (autoload).
- musica.gd: música de fondo (autoload).
- sonido.gd y assets/audio/: efectos sonoros y ambiente de maquinaria.
- decoracion.gd / transicion.gd: parallax, partículas y fundidos visuales.
- assets/: gráficos originales en PNG.
- tests/: pruebas automatizadas.

</details>

<details>
<summary><b>Pruebas automáticas</b></summary>

Son 14 y usan la física y los controles reales del juego. En una de ellas, un jugador automático completa el nivel 3 en los seis órdenes posibles. Desde la carpeta del proyecto, con `godot` en el PATH:

```bash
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
godot --headless --fixed-fps 60 --script res://tests/prueba_tuneles.gd
godot --headless --fixed-fps 60 --script res://tests/prueba_bombeo.gd
godot --headless --fixed-fps 60 --script res://tests/prueba_sobrecarga.gd
```

En modo headless no se reproduce audio: las pruebas solo verifican que las pistas existan y que se elija la correcta.

</details>

El historial completo de versiones está en [CHANGELOG.md](CHANGELOG.md).

---

Historia y empresa ficticias. Cualquier parecido con un corte de luz real es pura coincidencia. 😄
