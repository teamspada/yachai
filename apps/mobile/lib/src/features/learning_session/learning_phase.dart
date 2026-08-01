class LearningPhase {
  const LearningPhase({
    required this.worldId,
    required this.levelId,
    required this.id,
    required this.order,
    required this.paragraph,
    required this.question,
    required this.expectedAnswer,
    required this.evaluationCriteria,
    required this.hint,
    required this.ttsText,
    this.imageAsset,
    this.grade = 4,
  });

  final String worldId;
  final String levelId;
  final String id;
  final int order;
  final String paragraph;
  final String question;
  final String expectedAnswer;
  final List<String> evaluationCriteria;
  final String hint;
  final String ttsText;
  final String? imageAsset;
  final int grade;
}

/// Contenido mínimo para trabajar sin depender todavía de los assets de Ruta.
/// Diego puede reemplazar esta lista por el cargador de `worlds.json` sin
/// modificar la pantalla ni el controlador de la sesión.
const demoLearningPhases = <LearningPhase>[
  LearningPhase(
    worldId: 'bosque_magico',
    levelId: 'bosque_magico_nivel_01',
    id: 'bosque_magico_nivel_01_fase_01',
    order: 1,
    paragraph:
        'Una mañana, Nina encontró una pequeña semilla dorada entre las hojas. '
        'La guardó con cuidado en su bolsillo.',
    question: '¿Qué encontró Nina entre las hojas?',
    expectedAnswer: 'Encontró una pequeña semilla dorada.',
    evaluationCriteria: [
      'Menciona que Nina encontró una semilla.',
      'La respuesta está respaldada por el párrafo.',
    ],
    hint: 'Piensa en el objeto pequeño que Nina guardó.',
    ttsText:
        'Una mañana, Nina encontró una pequeña semilla dorada entre las hojas.',
  ),
  LearningPhase(
    worldId: 'bosque_magico',
    levelId: 'bosque_magico_nivel_01',
    id: 'bosque_magico_nivel_01_fase_02',
    order: 2,
    paragraph:
        'Nina plantó la semilla junto a su casa y la regó todos los días. '
        'Después de una semana, apareció un pequeño brote verde.',
    question: '¿Qué hizo Nina para ayudar a crecer la semilla?',
    expectedAnswer: 'La plantó y la regó todos los días.',
    evaluationCriteria: [
      'Menciona que Nina plantó la semilla.',
      'Menciona que la regó o cuidó con frecuencia.',
    ],
    hint: '¿Qué hizo Nina junto a su casa y qué hizo cada día?',
    ttsText: 'Nina plantó la semilla junto a su casa y la regó todos los días.',
  ),
  LearningPhase(
    worldId: 'bosque_magico',
    levelId: 'bosque_magico_nivel_02',
    id: 'bosque_magico_nivel_02_fase_01',
    order: 3,
    paragraph:
        'Con el paso de los meses, el brote se convirtió en un árbol pequeño. '
        'Una noche, sus ramas comenzaron a brillar como pequeñas estrellas.',
    question: '¿Cuándo comenzaron a brillar las ramas del árbol?',
    expectedAnswer: 'Comenzaron a brillar una noche.',
    evaluationCriteria: [
      'Menciona que ocurrió durante la noche.',
      'No confunde el momento con el día.',
    ],
    hint: 'Busca el momento del día en que ocurrió.',
    ttsText:
        'Una noche, las ramas comenzaron a brillar como pequeñas estrellas.',
  ),
  LearningPhase(
    worldId: 'bosque_magico',
    levelId: 'bosque_magico_nivel_02',
    id: 'bosque_magico_nivel_02_fase_02',
    order: 4,
    paragraph:
        'Nina llamó a sus amigos para mostrarles el árbol. Todos se sentaron '
        'cerca y prometieron cuidar juntos el bosque.',
    question: '¿Qué prometieron hacer Nina y sus amigos?',
    expectedAnswer: 'Prometieron cuidar juntos el bosque.',
    evaluationCriteria: [
      'Menciona que cuidarían el bosque.',
      'Reconoce que sería una tarea compartida.',
    ],
    hint: '¿Qué decidieron hacer todos juntos?',
    ttsText: 'Nina y sus amigos prometieron cuidar juntos el bosque.',
  ),
];
