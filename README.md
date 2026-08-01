# YachAI

> Tutor educativo de comprensión lectora con inteligencia artificial local para estudiantes de primaria en contextos con conectividad limitada.

YachAI es un proyecto para la competencia **Build with Gemma — GDG Lima AI Competition 2026**. Su objetivo es acompañar a estudiantes de primaria durante la lectura de cuentos breves, evaluar sus respuestas con Gemma y ofrecer retroalimentación adaptativa sin depender permanentemente de Internet.

El proyecto contribuye principalmente al **ODS 4: Educación de calidad** y, de manera complementaria, al **ODS 10: Reducción de las desigualdades**.

## El problema

Los estudiantes de primaria de zonas rurales pueden enfrentar dificultades de comprensión lectora, acceso limitado a acompañamiento personalizado y conectividad inestable. Muchas herramientas educativas con inteligencia artificial dependen de servicios en la nube, lo que reduce su utilidad cuando la conexión es intermitente o inexistente.

YachAI propone una experiencia de práctica que:

- funciona sobre una estación o dispositivo compartido;
- procesa localmente la sesión educativa crítica;
- reconoce lo que el estudiante comprendió antes de corregirlo;
- ofrece pistas y preguntas de seguimiento sin revelar inmediatamente la respuesta;
- guarda el perfil y el progreso en el dispositivo;
- complementa el trabajo docente, sin pretender reemplazarlo.

## Cómo funciona

El flujo objetivo del MVP es:

```text
Crear perfil
    → escoger un mundo y un nivel
    → leer un fragmento y escuchar una pregunta
    → responder por voz
    → transcribir localmente la respuesta
    → evaluar la comprensión con Gemma
    → recibir retroalimentación escrita y hablada
    → obtener estrellas y guardar el progreso
```

Gemma recibe únicamente el contexto educativo necesario: el grado, la lectura, la pregunta, la respuesta esperada, los criterios de evaluación y la respuesta del estudiante. La salida se valida antes de llegar a la aplicación y clasifica la comprensión como `correct`, `partial` o `incorrect`.

Ejemplo del resultado pedagógico esperado:

```json
{
  "comprehension_level": "partial",
  "evidence": "Reconoció una parte de la idea principal.",
  "feedback": "Entendiste una parte importante; revisemos qué ocurrió después.",
  "next_question": "¿Qué hizo el personaje para resolver el problema?",
  "show_answer": false
}
```

Los puntos, estrellas y medallas se calculan mediante reglas de la aplicación, no con el modelo.

## Arquitectura objetivo

La arquitectura es **edge-first**: la nube puede ampliar el sistema, pero no debe ser necesaria para iniciar, continuar o terminar una sesión.

```text
Aplicación Flutter
        │
        │ HTTP sobre una red local o hotspot
        ▼
Servicio edge en Python
        ├── STT local
        ├── Gemma local
        └── TTS local
```

Responsabilidades principales:

| Componente | Responsabilidad |
|---|---|
| Flutter | Experiencia del estudiante, contenido, perfil y progreso local |
| Servicio edge | API local y coordinación de los modelos |
| STT | Conversión de la respuesta hablada a texto |
| Gemma | Evaluación pedagógica estructurada y adaptativa |
| TTS | Lectura local de narraciones y retroalimentación |

Los contratos previstos para la integración son `GET /health`, `POST /transcribe`, `POST /evaluate` y `POST /speak`.

## Alcance del MVP

La demostración está diseñada alrededor de una experiencia breve y completa:

- un perfil local sin cuentas ni contraseñas;
- dos mundos funcionales: El bosque mágico (tres niveles) y La isla de las
  nubes (tres niveles, mayor dificultad);
- dos o tres fases de lectura por nivel;
- cuentos, preguntas, respuestas esperadas y rúbricas predefinidos;
- entrada por voz y revisión de la transcripción;
- evaluación local con Gemma;
- retroalimentación adaptativa y TTS;
- progreso, estrellas y logros almacenados localmente.

No forman parte del MVP el entrenamiento o fine-tuning de Gemma, la generación automática de cuentos, la autenticación en línea, la sincronización cloud, un dashboard docente, la analítica educativa formal ni un motor 3D.

## Estado actual

El repositorio está en una etapa inicial. Actualmente contiene el esqueleto de la aplicación Flutter en `apps/mobile`. El servicio edge, la integración con Gemma, STT, TTS, el contenido educativo y los flujos descritos en este documento forman parte de la implementación planificada del MVP.

Esta distinción es importante: las secciones anteriores describen el producto y la arquitectura objetivo, no funcionalidades ya terminadas.

## Estructura del repositorio

```text
.
├── apps/
│   └── mobile/          # Aplicación Flutter
├── .env.example        # Plantilla de configuración
└── README.md
```

La estructura objetivo incorporará `apps/edge-service` para la API y los modelos locales, además de assets de contenido dentro de la aplicación móvil.

## Ejecutar la aplicación actual

### Requisitos

- Flutter compatible con Dart `^3.12.2`.
- Android Studio, Xcode o un navegador configurado como destino de Flutter.

### Instalación

```bash
git clone <URL_DEL_REPOSITORIO>
cd yachai/apps/mobile
flutter pub get
flutter run
```

Para comprobar el estado del proyecto:

```bash
cd apps/mobile
flutter analyze
flutter test
```

## Principios pedagógicos y de seguridad

- Evaluar solo con la lectura y los criterios proporcionados.
- Aceptar paráfrasis, respuestas breves y errores ortográficos menores.
- Reconocer primero lo que el estudiante sí comprendió.
- Aplicar andamiaje antes de mostrar una respuesta.
- Mantener el diálogo dentro del contexto educativo.
- No almacenar audio por defecto.
- No enviar información personal identificable a los modelos.
- Utilizar perfiles ficticios o anónimos durante la demostración.
- Validar las respuestas estructuradas de Gemma en el servicio edge.

## Tecnologías previstas

- **Aplicación:** Flutter y Dart.
- **Servicio edge:** Python y FastAPI.
- **Modelo:** Gemma ejecutado localmente.
- **STT:** motor de transcripción local.
- **TTS:** Piper u otra alternativa local, con feedback textual como respaldo.
- **Persistencia:** almacenamiento local simple para perfiles y progreso.

Las variantes y herramientas concretas del servicio edge se confirmarán después de validar compatibilidad, latencia y consumo de recursos en el equipo de demostración.

## Hackathon

YachAI participa en **Build with Gemma — GDG Lima AI Competition**, dentro de los ejes:

1. Local AI & Edge Intelligence.
2. AI for Social Impact.
3. Multimodal AI Applications.

La prioridad es demostrar un flujo funcional en el que Gemma sea central, la inferencia pueda ejecutarse localmente y la retroalimentación cambie según la respuesta del estudiante.

## Limitaciones

YachAI es un prototipo educativo. Todavía no ha sido validado mediante una evaluación pedagógica formal ni demuestra mejoras reales de aprendizaje. El soporte para hardware, grados, idiomas y contextos escolares adicionales requiere pruebas posteriores con docentes y estudiantes.

## Equipo

- Anjali: aplicación base, perfil, navegación e Inicio.
- Salim: servicio edge, Gemma y STT.
- Diego: mundos, Ruta, contenido y recursos visuales.
- Daniel: experiencia de aprendizaje e integración móvil.
- Paul: progreso, TTS, Biblioteca, integración y demo.

## Licencia

La licencia del proyecto está pendiente de definición. Antes de distribuir o reutilizar el código, consulta la licencia que se incorpore al repositorio.
