# Pobla la sección de Eventos con la argumentación histórica completa de cada caso.
# Uso: rails runner db/events_argumentacion.rb
# - Unifica duplicados por título normalizado (conserva el registro más completo).
# - Rellena description (3 párrafos: contexto, desarrollo, consecuencias) y significance.
# - Corrige la fecha histórica de Radio Rebelde (24-feb-1958).

def norm(t)
  t.to_s.downcase.gsub(/[áàäâ]/, "a").gsub(/[éèëê]/, "e").gsub(/[íìïî]/, "i")
   .gsub(/[óòöô]/, "o").gsub(/[úùüû]/, "u").gsub(/ñ/, "n")
   .gsub(/[^a-z0-9 ]/, " ").gsub(/\s+/, " ").strip
end

EVENTS = {
  "Asalto al Cuartel Moncada" => {
    significance: "Amanecer de la lucha armada contra la dictadura batistiana.",
    description: <<~TXT
      El golpe de Estado de Batista del 10 de marzo de 1952 frustró la candidatura de los jóvenes ortodoxos y quebró la vía electoral. Ante la imposibilidad de derrotar la tiranía por las urnas, un grupo de jóvenes encabezados por Fidel Castro se organizó en la clandestinidad para iniciar la lucha armada, convencidos de que había llegado el momento de "los 100 años de lucha" por la independencia de Cuba.
      En la madrugada del 26 de julio de 1953, unos 135 revolucionarios atacaron el Cuartel Moncada de Santiago de Cuba con el objetivo de tomar las armas y dar inicio a la insurrección. El plan —apoyado en un desfile que debía encubrir la retirada— fracasó: la caravana de apoyo no llegó a tiempo y el tiroteo en el puesto de guardia dio la alarma. Muchos combatientes murieron en el combate, y en los días siguientes la represión se cobró la vida de decenas de prisioneros desarmados, torturados y asesinados por orden de la dictadura.
      A pesar del fracaso militar, el Moncada marcó el punto de no retorno: conmovió la opinión pública, despertó la conciencia nacional y dio origen al proceso que culminó en el 1 de enero de 1959. Fue el bautismo de fuego de la generación que protagonizaría la Revolución y la fecha fundacional de su movimiento.
    TXT
  },
  "Asalto al Cuartel Carlos Manuel de Céspedes" => {
    significance: "Acción complementaria del 26 de julio en Bayamo para tomar armas.",
    description: <<~TXT
      El asalto al Cuartel Moncada formaba parte de una operación mayor que incluía un segundo objetivo: el Cuartel Carlos Manuel de Céspedes de Bayamo, en la antigua provincia de Oriente. Su finalidad era distraer a las fuerzas de la dictadura y obtener armas y municiones para el movimiento.
      En la misma madrugada del 26 de julio de 1953, un grupo de 27 hombres al mando del capitán Raúl Martínez Ararás asaltó el cuartel bayamés. Los revolucionarios lograron tomar parcialmente la instalación y entregaron armas a la población, pero la falta de apoyo y la respuesta de los refuerzos enemigos los obligó a replegarse y dispersarse por los alrededores.
      La represión posterior alcanzó también a estos combatientes: varios fueron capturados, torturados y asesinados. La acción de Bayamo demostró que la insurrección del 26 de julio era una operación coordinada a nivel regional y compartió con el Moncada el martirio y el significado de aquel amanecer fundacional.
    TXT
  },
  "Alegato 'La Historia me Absolverá'" => {
    significance: "Manifiesto fundacional del movimiento revolucionario.",
    description: <<~TXT
      Tras el asalto al Moncada, la dictadura sometió a juicio a los sobrevivientes en Santiago de Cuba, en un proceso irregular y manipulado en el que el tribunal trató de juzgar también al propio régimen político. Fidel Castro, que tenía que responder por sus acciones, decidió asumir personalmente su defensa ante los tribunales.
      El 16 de octubre de 1953, ante una sala ocupada por oficiales y en un clima hostil, Fidel pronunció un alegato que duró cerca de dos horas. En él resumió los cien años de lucha del pueblo cubano, denunció el origen ilegal del régimen de Batista, expuso el programa de los moncadistas —la tierra, la industrialización, la vivienda, el desempleo, la educación y la salud— y cerró con la frase que dio título al texto: "Condenadme, no importa: la historia me absolverá".
      El alegato, difundido de forma clandestina, se convirtió en el manifiesto fundacional del movimiento revolucionario: definió los principios, el programa y el sentido histórico de la lucha. Condenado a 15 años de prisión, el texto del juicio se propagó por todo el país y nutrió el ideario de la generación que haría la Revolución.
    TXT
  },
  "Amnistía y salida de prisión" => {
    significance: "Liberación de los moncadistas y arranque de la reorganización del movimiento.",
    description: <<~TXT
      Los condenados del Moncada cumplían su sentencia en el Presidio Modelo de la Isla de Pinos, sometidos a un régimen carcelario que no logró quebrar su espíritu. Desde la cárcel, Fidel y sus compañeros mantuvieron la organización y difundieron sus ideas, mientras una campaña nacional e internacional —encabezada por las madres y esposas de los presos— exigía su libertad.
      El 15 de mayo de 1955, el gobierno de Batista concedió una amnistía, presionado por el clamor popular y el descrédito internacional de la dictadura. Fidel y los demás moncadistas salieron de prisión y fueron recibidos en La Habana por multitudes que los convirtieron en héroes nacionales.
      La libertad abrió una nueva etapa: Fidel relanzó la organización del movimiento, impulsó la unidad de los sectores democráticos y, ante la imposibilidad de actuar abiertamente, decidió preparar en el exilio la expedición que retomaría la lucha armada. Poco después nacía formalmente el Movimiento 26 de Julio.
    TXT
  },
  "Fundación del Movimiento 26 de Julio" => {
    significance: "Nace la organización que conducirá la Revolución.",
    description: <<~TXT
      Tras la amnistía de 1955, los moncadistas liberados se enfrentaron a un doble desafío: reorganizar a los sobrevivientes y ampliar la base social del movimiento en un país donde la dictadura cerraba todos los canales legales. Fidel impulsó desde La Habana la creación de una organización política clandestina, celular y disciplinada, capaz de dirigir tanto la lucha en el llano como la futura insurrección armada.
      El 12 de junio de 1955 se constituyó formalmente el Movimiento 26 de Julio, que tomó su nombre de la fecha del asalto al Moncada. El acta fundacional estableció un programa mínimo —restaurar la Constitución de 1940, elecciones limpias y justicia social— y un método: la insurrección armada como vía para derrocar la tiranía. Al movimiento se integraron estudiantes, obreros, campesinos, profesionales y mujeres de todo el país.
      El Movimiento se convirtió en el instrumento de unidad de la lucha: organizó el trabajo clandestino en las ciudades, financió la expedición del Granma y extendió su influencia por toda la isla, preparando el terreno político y militar del triunfo de 1959.
    TXT
  },
  "Exilio de Fidel Castro a México" => {
    significance: "Fidel prepara en México la expedición liberadora.",
    description: <<~TXT
      Amenazado por la dictadura y con el proyecto de invasión en marcha, Fidel Castro partió al exilio el 7 de julio de 1955. México se convirtió en el centro de operaciones de la conspiración: allí confluían los exiliados cubanos y los jóvenes que, desde toda América Latina, respondían al llamado de la lucha.
      En Ciudad de México, Fidel organizó el movimiento, consiguió los fondos para la expedición —con aportes de los propios revolucionarios y de exiliados generosos—, compró el yate Granma y estableció el campamento de entrenamiento en la hacienda Santa Rosa, donde decenas de reclutas recibieron instrucción militar bajo la dirección del coronel español Alberto Bayo.
      El exilio mexicano fue la fragua de la expedición: allí se reclutó y entrenó a los 82 hombres que zarparían hacia Cuba, se forjaron las alianzas internacionales del movimiento y se consolidó el liderazgo de Fidel. De ese proceso salió también el encuentro con el Che Guevara, decisivo para el futuro de la Revolución.
    TXT
  },
  "Reunión con el Che Guevara" => {
    significance: "El Che se incorpora a la expedición revolucionaria.",
    description: <<~TXT
      El médico argentino Ernesto Guevara había vivido la caída del gobierno progresista de Jacobo Árbenz en Guatemala en 1954, experiencia que lo convenció de la necesidad de la lucha armada. En México entró en contacto con los círculos revolucionarios latinoamericanos y con los exiliados cubanos del movimiento de Fidel Castro.
      En marzo de 1956, en la casa de María Antonia González, se produjo el histórico primer encuentro entre Fidel y el Che. La conversación selló el pacto: el Che se incorporó a la expedición como médico de la columna —aunque pronto se revelaría como combatiente y jefe militar— y adoptó la causa de la Revolución Cubana como propia, a la que se mantuvo fiel hasta su muerte.
      La incorporación del Che cambió el curso de la lucha: su formación militar, su convicción internacionalista y su capacidad de mando fueron decisivas en el Ejército Rebelde, desde la columna guerrillera que dirigió en Las Villas hasta la batalla de Santa Clara. El encuentro de 1956 forjó una de las alianzas más célebres del siglo XX.
    TXT
  },
  "Partida del Granma" => {
    significance: "Los 82 expedicionarios parten hacia Cuba.",
    description: <<~TXT
      Tras meses de preparación en México, el proyecto expedicionario estaba listo a fines de 1956. El yate Granma, comprado con los fondos del movimiento y concebido para una docena de personas, había sido reparado y equipado para el transporte de los combatientes, que se concentraron en Tuxpan, en la costa del golfo de México.
      La madrugada del 25 de noviembre de 1956, el Granma zarpó de Tuxpan con 82 expedicionarios a bordo, en condiciones extremas de hacinamiento y con la mar gruesa como enemigo. El plan original preveía desembarcar en Cuba el 30 de noviembre, en coordinación con un levantamiento en Santiago de Cuba dirigido por Frank País.
      La travesía se prolongó más de lo previsto por las tormentas y el estado del mar: el desembarco se retrasó dos días, lo que rompió la coordinación con el alzamiento de Santiago. El 2 de diciembre, tras una odisea de siete días, el yate encalló en los manglares de la provincia de Oriente, dando comienzo a la fase final de la lucha.
    TXT
  },
  "Desembarco del Granma" => {
    significance: "Llega la expedición: comienza la guerra en la Sierra.",
    description: <<~TXT
      Después de siete días de navegación entre tormentas y con la tripulación al límite, el Granma encalló el 2 de diciembre de 1956 en la costa sur de Oriente, en la zona de Los Cayuelos, cerca de Las Coloradas. La aviación enemiga, alertada, bombardeó la zona mientras la columna expedicionaria se abría paso por los pantanos de Niquero.
      Los expedicionarios desembarcaron sin armas suficientes y agotados por la travesía; muchos perdieron equipos en los manglares y la columna avanzó hambrienta y enferma hacia tierra firme. El gobierno de Batista, informado del desembarco, movilizó sus tropas para cercar a los recién llegados.
      El desembarco fue el inicio de la guerra de guerrillas en la Sierra Maestra. Aunque la expedición llegó rota y perseguida, el hecho de que los 82 hombres hubieran alcanzado la isla viva la llama de la insurrección: pocos días después, en Alegría de Pío, la columna sufrió su primera gran dispersión.
    TXT
  },
  "Combate de Alegría de Pío" => {
    significance: "Primera derrota y reagrupamiento de la guerrilla en la Sierra.",
    description: <<~TXT
      Tres días después del desembarco, el 5 de diciembre de 1956, la columna expedicionaria —agotada, con hambre y sin descanso— se detuvo a descansar en un cañaveral de la finca Alegría de Pío. Allí, sorprendida por tropas del ejército que habían sido alertadas por un campesino, fue atacada sin previo aviso.
      El ataque dispersó a los revolucionarios. En medio del fuego, Fidel pronunció la consigna que se hizo leyenda: "El que tenga que morir, que muera". El Che, herido, logró escapar junto a un pequeño grupo; otros cayeron o fueron capturados y asesinados. La columna quedó fragmentada en pequeños grupos que vagaron por la Sierra.
      En las semanas siguientes, los sobrevivientes se fueron reagrupando en las montañas hasta reunir apenas una docena de hombres. Alegría de Pío enseñó a la guerrilla la lección del campamento y del descanso: de aquella dispersión nació, paradójicamente, el núcleo del Ejército Rebelde que meses después libraría la guerra desde la Sierra Maestra.
    TXT
  },
  "Combate de La Plata" => {
    significance: "Primera victoria armada de la guerrilla.",
    description: <<~TXT
      Reagrupados en la Sierra Maestra, los sobrevivientes de Alegría de Pío emprendieron la primera acción de la guerrilla reorganizada: atacar el pequeño cuartel de La Plata, situado junto al río del mismo nombre, en el corazón de la Sierra. La acción buscaba obtener armas y demostrar la existencia de una fuerza combatiente.
      En la madrugada del 17 de enero de 1957, los rebeldes sorprendieron al puesto militar, lo tomaron y capturaron su armamento, que pasó a engrosar el arsenal de la guerrilla. La victoria fue completa: sin bajas propias, la columna repartió las armas entre los hombres que habían llegado sin fusiles.
      La Plata fue el punto de inflexión de la guerra: demostró que la guerrilla era viable, que la Sierra ofrecía refugio y que el pueblo campesino apoyaba a los rebeldes. Desde entonces la columna de Fidel pudo crecer, atender a la prensa extranjera y preparar las operaciones que consolidaron el frente guerrillero.
    TXT
  },
  "Entrevista de Fidel con el NYT" => {
    significance: "La entrevista de Matthews revela al mundo la guerrilla.",
    description: <<~TXT
      A principios de 1957, la dictadura aseguraba que Fidel Castro estaba muerto y que la expedición del Granma había sido aniquilada. En el ambiente internacional, la duda era real: nadie sabía con certeza si la guerrilla existía. El periodista Herbert Matthews, del diario The New York Times, viajó a Cuba decidido a averiguarlo.
      Matthews logró llegar hasta la Sierra Maestra y entrevistó a Fidel en plena montaña, en febrero de 1957. La imagen del joven barbado con su fusil y sus hombres, viva y con el apoyo de la población, contradijo todas las afirmaciones oficiales. La entrevista, publicada el 24 de febrero de 1957, dio la vuelta al mundo y desmontó la propaganda de la tiranía.
      La entrevista tuvo un efecto demoledor para la dictadura y un enorme impacto moral para el movimiento: devolvió a la lucha su dimensión internacional, desacreditó al régimen y facilitó el reclutamiento y la solidaridad. Fue el primer gran acto de contrainformación de la Revolución, antes incluso de que existiera Radio Rebelde.
    TXT
  },
  "Ataque al Palacio Presidencial" => {
    significance: "El Directorio Revolucionario asalta el Palacio Presidencial.",
    description: <<~TXT
      Mientras la guerrilla crecía en la Sierra Maestra, en la capital se tejía otra conspiración: el Directorio Revolucionario, organización de la Federación Estudiantil Universitaria liderada por José Antonio Echeverría, preparaba un golpe de audacia máxima: asaltar el Palacio Presidencial y ajusticiar a Batista.
      El 13 de marzo de 1957, un grupo de asaltantes del Directorio atacó el Palacio mientras Echeverría tomaba la emisora Radio Reloj para anunciar el triunfo. La acción fracasó: los asaltantes no lograron llegar hasta Batista y cayeron casi en su totalidad; Echeverría murió en las inmediaciones del Palacio tras ser abatido cuando salía de la radio.
      El ataque dejó un saldo trágico pero también un enorme impacto moral: demostró que la oposición armada existía también en las ciudades y golpeó el prestigio de la tiranía. El 13 de marzo se sumó a los grandes mártires de la lucha, y el Directorio Revolucionario continuó después su actuación en las montañas del Escambray.
    TXT
  },
  "Combate de El Uvero" => {
    significance: "Victoria rebelde que consolida la guerrilla en la Sierra.",
    description: <<~TXT
      A mediados de 1957, la guerrilla necesitaba armas y una victoria que afirmara su autoridad en la Sierra Maestra. El cuartel costero de El Uvero, mal pertrechado y aislado en la zona oriental de la Sierra, era el objetivo elegido para una operación que pondría a prueba la capacidad de combate de la columna.
      El 28 de mayo de 1957, los rebeldes atacaron el cuartel en un combate frontal que duró cerca de tres horas, con fuego intenso de ambos lados. La victoria rebelde fue clara: se capturó el armamento del cuartel y se logró una demostración de fuerza que conmocionó a la dictadura, aunque la columna sufrió bajas importantes, entre ellas la herida del Che.
      El Uvero marcó la madurez militar de la guerrilla: demostró que podía librar combates regulares y no solo emboscadas. La herida del Che y la necesidad de reorganizar la columna llevaron a Fidel a crear la Segunda Columna, al mando del Che, decisión que multiplicó la fuerza rebelde y preparó la expansión de la guerra.
    TXT
  },
  "Manifiesto de la Sierra Maestra" => {
    significance: "Programa de unidad de la oposición anti-batistiana.",
    description: <<~TXT
      En el verano de 1957, la dictadura insistía en presentar la guerra como un conflicto regional y en descalificar a la guerrilla. Para responder, Fidel Castro impulsó desde la Sierra un documento de unidad que agrupara a todos los sectores que luchaban contra la tiranía, más allá de las diferencias tácticas.
      El 12 de julio de 1957 se difundió el Manifiesto de la Sierra Maestra, firmado por Fidel Castro y Felipe Pazos, con la adhesión de Raúl Chibás. El texto proponía un programa común: cese de la represión, gobierno provisional, restablecimiento de las libertades y elecciones generales, y condenaba tanto la dictadura como las soluciones de fuerza impuestas desde fuera.
      El manifiesto logró su propósito político: presentó al movimiento como una alternativa nacional unificada, aisló a la tiranía y ganó simpatías entre los sectores democráticos. Aunque la unidad formal no se concretó plenamente, el documento quedó como la base programática que orientó la etapa final de la lucha.
    TXT
  },
  "Asesinato de Frank País" => {
    significance: "Cae el organizador del llano y crece la rebeldía popular.",
    description: <<~TXT
      Frank País García era, con apenas 22 años, el organizador del Movimiento 26 de Julio en el llano y el jefe de la conspiración en Santiago de Cuba, la segunda ciudad del país. Su capacidad de movilización —huelgas, sabotajes, propaganda, apoyo a la Sierra— lo había convertido en uno de los hombres más buscados de la dictadura.
      El 30 de julio de 1957, Frank País fue asesinado en plena calle de Santiago por agentes de la policía, que lo acribillaron a pesar de estar desarmado. La noticia desató la indignación popular: el sepelio se convirtió en una manifestación masiva, las santiagueras vestidas de negro desfilaron por la ciudad y una huelga general espontánea paralizó el oriente del país.
      La muerte de Frank País conmovió a Cuba y al mundo y fortaleció la causa revolucionaria: la represión de la dictadura quedó retratada ante la opinión pública y miles de jóvenes se sumaron a la lucha. Su asesinato selló también la alianza definitiva entre la Sierra y el llano, que meses después convergieron en la guerra de liberación.
    TXT
  },
  "Creación de Radio Rebelde" => {
    significance: "La voz de la Sierra llega a todo el país.",
    description: <<~TXT
      En los primeros años de la guerra, la dictadura controlaba todos los medios de comunicación y presentaba la Sierra Maestra como un foco de "bandoleros" sin apoyo. Para romper el cerco informativo, Fidel Castro impulsó la creación de una emisora clandestina que llevara la verdad de la guerrilla a todo el país.
      El 24 de febrero de 1958 se produjo la primera transmisión de Radio Rebelde, desde las montañas de la Sierra Maestra. La emisora difundía noticias de la guerra, arengas revolucionarias y música cubana, y se convirtió en el puente entre la guerrilla y el pueblo, que la sintonizaba a pesar de las prohibiciones.
      Radio Rebelde fue decisiva en la etapa final: coordinó el llamado a la huelga general de abril, informó de la caída de cada bastión de la dictadura y mantuvo la moral de la población. Su lema —"Aquí Radio Rebelde"— quedó grabado en la memoria nacional como la voz de la Revolución en marcha.
    TXT
  },
  "Huelga General Revolucionaria" => {
    significance: "La huelga de abril fracasa y la Sierra asume el liderazgo de la lucha.",
    description: <<~TXT
      A comienzos de 1958, el Movimiento 26 de Julio impulsó una estrategia combinada: mientras la guerrilla presionaba desde la Sierra, el llano organizaría una huelga general que paralizara el país y provocara la caída de la dictadura. La convocatoria se fijó para el 9 de abril de 1958.
      La huelga fracasó: la represión preventiva, la falta de coordinación entre los dirigentes del llano y la decisión de Fidel de no desconocer el paro anticipado desarticularon la convocatoria. Solo algunos sectores obreros de las ciudades se sumaron parcialmente, y la represión golpeó duramente a los cuadros clandestinos de todo el país.
      El revés tuvo una consecuencia estratégica: a partir de entonces, la dirección del proceso se concentró definitivamente en la Sierra, bajo el mando militar de Fidel. El llano se reorganizó para apoyar la guerra y la guerrilla se convirtió en el centro del poder real, preparando la ofensiva final que culminaría en enero de 1959.
    TXT
  },
  "Ofensiva del Ejército en Sierra Maestra" => {
    significance: "El ejército de Batista fracasa en su ofensiva final contra la Sierra.",
    description: <<~TXT
      A fines de mayo de 1958, el régimen de Batista lanzó su última gran ofensiva: más de diez mil soldados, apoyados por aviación, artillería y tanques, avanzaron sobre la Sierra Maestra con el objetivo de aniquilar a la guerrilla en un plazo de semanas. El ejército disfrutaba de superioridad aplastante en hombres y medios.
      La guerrilla, con apenas unos cientos de combatientes, respondió con la guerra de desgaste: emboscadas constantes, hostigamiento de columnas, cortes de carreteras y líneas de abastecimiento. Los combates del Jigüe, Santo Domingo y otras acciones fueron desangrando a las columnas enemigas, que avanzaban sin conocer el terreno y sin apoyo de la población.
      A fines de julio de 1958, la ofensiva se desmoronó: el ejército se replegó en desorden dejando cientos de muertos, heridos, prisioneros y grandes cantidades de armamento en manos rebeldes. La victoria invirtió la correlación de fuerzas: la Sierra quedó libre, la moral de la dictadura se derrumbó y la guerrilla pudo pasar a la contraofensiva hacia el llano.
    TXT
  },
  "Invasión a Occidente" => {
    significance: "La guerra se extiende al centro del país.",
    description: <<~TXT
      La victoria sobre la ofensiva del ejército en el verano de 1958 abrió una nueva fase: la guerrilla decidió llevar la guerra al corazón del país. Fidel ordenó la salida de dos columnas hacia Las Villas, en el centro de Cuba, para cortar la isla en dos y amenazar el occidente, donde se concentraba el poder de la dictadura.
      El 21 de agosto de 1958 partieron la Columna 8 "Ciro Redondo", al mando del Che Guevara, y la Columna 2 "Antonio Maceo", al mando de Camilo Cienfuegos. Tras una marcha de cientos de kilómetros, con combates en el camino, ambas columnas llegaron al Escambray en octubre y abrieron el frente del centro.
      La invasión cambió la geografía de la guerra: el régimen quedó aislado en las ciudades, el pueblo de Las Villas se sumó a la rebelión y la capital perdió su retaguardia. La decisión de Fidel fue el preludio de la campaña final que, dos meses después, culminaría con la toma de Santa Clara y la caída de la dictadura.
    TXT
  },
  "Batalla de Yaguajay" => {
    significance: "Camilo toma Yaguajay y se abre la recta final.",
    description: <<~TXT
      En diciembre de 1958, la Columna 2 "Antonio Maceo", al mando de Camilo Cienfuegos, se enfrentó a uno de los últimos bastiones del ejército en Las Villas: el cuartel de Yaguajay, defendido por una compañía al mando del capitán Alfredo Abad, con órdenes de resistir a toda costa.
      El cerco se prolongó durante diez días de combates duros y continuos, en los que la guarnición resistió con fuego intenso y la columna rebelde estrechó el anillo sin ceder. Finalmente, agotadas las municiones y sin esperanzas de refuerzos, la guarnición se rindió el 30 de diciembre de 1958, entregando armas y municiones a los rebeldes.
      La rendición de Yaguajay liberó las fuerzas de Camilo, que se incorporaron de inmediato a la batalla final de Santa Clara. La victoria, una de las más célebres del Ejército Rebelde, cortó las comunicaciones del centro del país y selló la gloria militar de Camilo Cienfuegos en los días que precedieron a la caída de la dictadura.
    TXT
  },
  "Batalla de Santa Clara" => {
    significance: "Santa Clara derriba la dictadura de Batista.",
    description: <<~TXT
      A fines de diciembre de 1958, sobre la ciudad de Santa Clara convergieron las fuerzas rebeldes: la Columna 8 del Che Guevara, las fuerzas de Camilo Cienfuegos y combatientes del Directorio Revolucionario del Escambray. La dictadura había concentrado en la ciudad sus mejores unidades, incluidas tropas de elite y un tren blindado.
      El 28 de diciembre comenzó el asalto a la ciudad. Los rebeldes volaron el puente sobre el río y descarrilaron el tren blindado, que quedó inutilizado en plena vía y se convirtió en el símbolo del colapso enemigo. El 31 de diciembre, tras tres días de combates urbanos, Santa Clara cayó en manos de los rebeldes.
      La caída de Santa Clara fue el golpe final: la madrugada del 1 de enero de 1959, Batista huyó del país y la dictadura se derrumbó sin resistencia. La batalla de Santa Clara quedó como la mayor victoria militar del Ejército Rebelde y el acontecimiento que precipitó el triunfo definitivo de la Revolución.
    TXT
  },
  "Fuga de Batista y toma de La Habana" => {
    significance: "La dictadura cae y el pueblo ocupa el poder.",
    description: <<~TXT
      En la madrugada del 1 de enero de 1959, mientras el país se enteraba de la caída de Santa Clara, Batista abandonó Cuba con sus principales colaboradores, llevándose parte del tesoro del estado. La dictadura que había gobernado desde el golpe de 1952 se desmoronó en cuestión de horas.
      El régimen intentó sobrevivir con una junta militar que tomó el poder, pero Fidel, desde Santiago, llamó a la huelga general y a la movilización popular para impedir el "golpe de estado disfrazado". El pueblo ocupó las calles, las ciudades quedaron paralizadas y las columnas rebeldes —la de Camilo y la del Che— entraron en La Habana en los primeros días de enero.
      La toma de La Habana selló el triunfo: la autoridad pasó de las armas de la dictadura al pueblo en armas, y el nuevo gobierno revolucionario comenzó a funcionar bajo la presión de las masas. La fuga de Batista y la entrada de los rebeldes cerraron seis años y medio de tiranía y abrieron la etapa de las transformaciones revolucionarias.
    TXT
  },
  "Triunfo de la Revolución" => {
    significance: "El 1 de enero de 1959 triunfa la Revolución Cubana.",
    description: <<~TXT
      El 1 de enero de 1959 no fue un simple cambio de gobierno: fue el resultado de más de seis años de lucha armada que habían comenzado con el asalto al Moncada y culminaban con la victoria del Ejército Rebelde. La caída de Santa Clara, la fuga de Batista y la entrada de las columnas rebeldes en La Habana sellaron el triunfo en pocas horas.
      Fidel Castro proclamó la victoria desde Santiago de Cuba, en el Parque Céspedes, ante una multitud que lo aclamaba, y anunció el programa de la Revolución: justicia, reforma agraria, educación y la restauración de la dignidad nacional. El pueblo, que había sufrido la represión, salió a las calles a celebrar el fin de la dictadura.
      El triunfo de 1959 transformó la historia de Cuba y de América: se inició un proceso de reformas radicales —la reforma agraria, la nacionalización de los servicios y la industria, la alfabetización— que chocó con los intereses de Estados Unidos y redefinió la política del hemisferio. La Revolución Cubana se convirtió en un símbolo de independencia y justicia social para los pueblos del mundo.
    TXT
  },
  "Caravana de la Libertad" => {
    significance: "Fidel entra triunfal en La Habana.",
    description: <<~TXT
      Tras el triunfo del 1 de enero de 1959, Fidel Castro emprendió el viaje que lo llevó desde Santiago de Cuba hasta La Habana: la Caravana de la Libertad. A lo largo de miles de kilómetros, el pueblo de cada ciudad y pueblo salió a recibirlo en concentraciones multitudinarias que mostraban el apoyo masivo a la Revolución.
      La caravana avanzó lenta, detenida por el fervor popular, y el 8 de enero de 1959 entró en La Habana entre una multitud que desbordó la capital. En el antiguo Palacio Presidencial y en la escalinata de la Universidad, Fidel pronunció discursos históricos en los que convocó al pueblo a defender la Revolución y a las armas si fuera necesario.
      La Caravana de la Libertad fue el acto de legitimación más grande de la Revolución: el pueblo se reconoció en su líder y se comprometió con el proceso. También fue el escenario de los primeros choques con el poder establecido, incluida la famosa escena de las palomas en la capital, símbolo de la confianza popular en el nuevo gobierno.
    TXT
  },
  "Fidel Castro asume como Primer Ministro" => {
    significance: "Fidel asume la dirección del gobierno revolucionario.",
    description: <<~TXT
      Tras el triunfo de la Revolución, se constituyó un gobierno provisional presidido por Manuel Urrutia y encabezado por José Miró Cardona como Primer Ministro. Pero la dirección real del proceso residía en el pueblo en armas y en el liderazgo de Fidel Castro, que concentraba la autoridad moral y militar de la Revolución.
      El 16 de febrero de 1959, Fidel asumió el cargo de Primer Ministro en un contexto de tensiones con el gobierno provisional y de presiones del poder tradicional. Su programa inmediato fue claro: depuración de los responsables de la represión, reforma agraria, lucha contra el latifundio y la corrupción, y restauración de la soberanía nacional.
      La asunción de Fidel aceleró las transformaciones: en los meses siguientes se dictaron las primeras leyes revolucionarias —la reforma agraria de mayo, la rebaja de los alquileres, la intervención de los monopolios— que comenzaron a cambiar la estructura económica y social del país y a enfrentar al nuevo poder con los intereses de la oligarquía y de Estados Unidos.
    TXT
  },
  "Ley de Reforma Agraria" => {
    significance: "La reforma agraria: la tierra para el campesino.",
    description: <<~TXT
      El latifundio era el problema más grave de la sociedad cubana: grandes extensiones de tierra en manos de unas pocas familias y compañías extranjeras, mientras millones de campesinos vivían en condiciones de miseria y analfabetismo. La reforma agraria era el compromiso central del programa de la Revolución.
      El 17 de mayo de 1959, en La Plata, en plena Sierra Maestra, el gobierno revolucionario firmó la Ley de Reforma Agraria: limitó la propiedad de la tierra a 30 caballerías, entregó las tierras expropiadas a los campesinos, creó el Instituto Nacional de Reforma Agraria (INRA) y estableció un plan de créditos, cooperativas y producción para el campo.
      La reforma agraria transformó el campo cubano y enfrentó a la Revolución con los intereses de la oligarquía azucarera y de las compañías estadounidenses, que poseían enormes latifundios. La ley fue el detonante del conflicto con Estados Unidos y el primer gran acto de soberanía económica del nuevo gobierno: cambió para siempre la estructura de la propiedad en Cuba.
    TXT
  },
  "Constitución del INRA" => {
    significance: "El INRA ejecuta la reforma agraria en el campo cubano.",
    description: <<~TXT
      La Ley de Reforma Agraria del 17 de mayo de 1959 creó el Instituto Nacional de Reforma Agraria (INRA) como organismo rector de la transformación del campo. Su función era enorme: ejecutar las expropiaciones, organizar la entrega de tierras, impulsar las cooperativas y planificar la producción agrícola del país.
      El INRA asumió la administración de las tierras expropiadas, organizó a los campesinos en cooperativas y granjas estatales, y puso en marcha planes de crédito, mecanización y asistencia técnica. A fines de 1959 y durante 1960, el Instituto se convirtió en el verdadero motor de la economía revolucionaria, con una estructura que llegó a todos los rincones del país.
      La constitución del INRA marcó la institucionalización de la reforma: la tierra dejó de ser un símbolo y pasó a ser administrada por el estado revolucionario. Su actuación fue decisiva en el enfrentamiento con Estados Unidos, pues muchas de las expropiadas eran propiedades norteamericanas, y en la configuración del nuevo modelo económico.
    TXT
  },
  "Explosión del vapor La Coubre" => {
    significance: "La Coubre: más de cien muertos y nace la milicia popular.",
    description: <<~TXT
      El 4 de marzo de 1960, el vapor francés La Coubre, cargado con armas y municiones que Cuba había comprado para su defensa, explotó en el puerto de La Habana. Una primera explosión devastó la nave y los muelles, y una segunda, más potente, se produjo cuando los equipos de rescate trabajaban entre los escombros.
      El saldo fue trágico: más de cien muertos y varios cientos de heridos, entre trabajadores portuarios, milicianos y personal de emergencia. El pueblo habanero acudió en masa a la zona del desastre, y en el sepelio de las víctimas Fidel atribuyó la responsabilidad del sabotaje a Estados Unidos, que preparaba la agresión contra la isla.
      La Coubre marcó un punto de inflexión: el peligro real de agresión llevó a la creación de las Milicias Nacionales Revolucionarias, la organización que puso las armas en manos del pueblo. El desastre unió a la población en la defensa de la Revolución y fue uno de los episodios que aceleraron la ruptura con Estados Unidos.
    TXT
  },
  "Nacionalizaciones" => {
    significance: "Octubre de 1960: el estado asume la economía cubana.",
    description: <<~TXT
      La Revolución había sufrido desde 1959 la hostilidad de Estados Unidos: la reducción de la cuota azucarera, el recorte del crédito y las amenazas de agresión. La respuesta del gobierno revolucionario fue la recuperación de la soberanía económica mediante la nacionalización de los sectores claves de la economía.
      El 13 de octubre de 1960, el gobierno dictó la ley que nacionalizó las mayores empresas industriales y comerciales del país, incluidos los bancos, las refinerías y las propiedades de las compañías estadounidenses y de los colaboradores de la dictadura. La Ley 851, complementada el 24 de octubre con la intervención de más de trescientas empresas, puso la economía bajo control del estado.
      Las nacionalizaciones cambiaron la estructura de poder del país: el estado revolucionario pasó a controlar la banca, la industria, el comercio y los servicios. La medida, respondida por Estados Unidos con la ruptura de relaciones y el bloqueo, marcó la definición definitiva del modelo socialista y el punto de no retorno en el enfrentamiento con la potencia del norte.
    TXT
  },
  "Campaña Nacional de Alfabetización" => {
    significance: "Cuba se declara territorio libre de analfabetismo.",
    description: <<~TXT
      En 1959, cerca de un millón de cubanos no sabía leer ni escribir. El gobierno revolucionario declaró 1961 el "Año de la Educación" y lanzó la Campaña Nacional de Alfabetización: más de cien mil jóvenes brigadistas —los "Conrado Benítez"— y alfabetizadores populares salieron a campos, barrios y montañas para enseñar a leer y escribir a los compatriotas.
      El método, basado en la cartilla "Venceremos", combinó la enseñanza con la organización social: cada alfabetizador vivía en la casa de su alumno, compartiendo su vida y sus problemas. La campaña llegó a todos los rincones del país, incluidos los lugares más recónditos, y se convirtió en la mayor movilización educativa de la historia de Cuba.
      En diciembre de 1961, ante la UNESCO, Cuba se declaró territorio libre de analfabetismo, con más de setecientos mil nuevos alfabetizados. La campaña, que costó la vida de brigadistas como el propio Conrado Benítez, asesinado por bandas contrarrevolucionarias, fue el símbolo de la Revolución educativa y uno de sus grandes logros sociales.
    TXT
  },
  "Ruptura de relaciones con Estados Unidos" => {
    significance: "Estados Unidos rompe relaciones con Cuba revolucionaria.",
    description: <<~TXT
      Las tensiones entre Cuba y Estados Unidos se habían agudizado durante 1960: las nacionalizaciones, las denuncias de agresión y la alianza con la Unión Soviética habían llevado el conflicto a un punto crítico. La ruptura del diálogo se precipitó en los últimos meses del año, en plena campaña electoral norteamericana.
      El 3 de enero de 1961, el gobierno de Dwight Eisenhower anunció la ruptura de relaciones diplomáticas con Cuba, alegando el deterioro insostenible de los vínculos bilaterales. La embajada de Estados Unidos en La Habana cerró sus puertas y Cuba respondió con la declaración de su voluntad de seguir su camino independiente.
      La ruptura cerró la puerta a cualquier arreglo y preparó el escenario de la agresión: meses después, el gobierno de Kennedy lanzaría la invasión de Bahía de Cochinos. Para Cuba, la ruptura significó la definición de su política exterior soberana, el acercamiento pleno al campo socialista y la certeza de que el conflicto con la potencia hegemónica se decidiría por otros medios.
    TXT
  },
  "Bombardeo a aeropuertos" => {
    significance: "El preludio aéreo de la invasión de Girón.",
    description: <<~TXT
      A mediados de abril de 1961, la operación militar preparada por la CIA contra Cuba entró en su fase ejecutiva. El sábado 15 de abril, aviones B-26 con insignias cubanas falsas bombardearon los aeropuertos militares de San Antonio de los Baños, Ciudad Libertad y Santiago de Cuba, con el objetivo de destruir la pequeña fuerza aérea revolucionaria antes de la invasión.
      El bombardeo causó siete muertos y decenas de heridos, pero fracasó en su objetivo principal: la mayor parte de la aviación cubana se salvó, gracias a la dispersión de los aviones y a la resistencia de los milicianos. En el mismo acto, la farsa internacionalista de la administración Kennedy quedó en evidencia cuando se denunció la participación norteamericana.
      El sepelio de las víctimas, el 16 de abril en la capital, fue el escenario del momento más definitorio de la Revolución: Fidel Castro proclamó el carácter socialista del proceso. El bombardeo, que pretendía allanar el camino a la invasión, terminó uniendo al pueblo y anunciando la resistencia que se libraría dos días después en Girón.
    TXT
  },
  "Carácter socialista de la Revolución" => {
    significance: "Cuba se declara socialista.",
    description: <<~TXT
      La tarde del 16 de abril de 1961, el pueblo de La Habana se concentró en la esquina de 23 y 12 para despedir a los combatientes que marchaban a defender la costa, en vísperas de la invasión. Allí, ante el sepelio de las víctimas del bombardeo del día anterior, Fidel Castro pronunció el discurso que definió la Revolución.
      "El socialismo y el imperialismo no pueden coexistir", proclamó Fidel, y declaró ante el mundo: "Esta es la Revolución socialista y democrática de los humildes, con los humildes y para los humildes". La proclamación, que se producía en plena amenaza de agresión, convirtió el proceso cubano en la primera revolución socialista del continente americano.
      La declaración tuvo consecuencias inmediatas y duraderas: posicionó a Cuba en el campo socialista en vísperas de la invasión, selló la alianza con la Unión Soviética y definió el rumbo ideológico del país para las décadas siguientes. El 16 de abril de 1961 quedó grabado como la fecha en que la Revolución asumió plenamente su carácter.
    TXT
  },
  "Invasión de Bahía de Cochinos" => {
    significance: "Girón: la Revolución vence la invasión.",
    description: <<~TXT
      El 17 de abril de 1961, una fuerza de más de mil quinientos mercenarios entrenados por la CIA —la Brigada 2506— desembarcó en las playas Girón y Larga, en la costa sur de la provincia de Matanzas, con el objetivo de establecer una cabeza de playa y derrocar a la Revolución. La agresión contaba con apoyo naval y aéreo de Estados Unidos.
      La respuesta fue inmediata: el ejército revolucionario y las milicias populares, movilizadas por Fidel en persona, cerraron el cerco sobre los invasores. Durante tres días se libraron combates duros en el terreno pantanoso de la zona, mientras la aviación cubana hundía los buques de suministro enemigos y la artillería castigaba la cabeza de playa.
      El 19 de abril, la Brigada 2506 se rindió: unos mil doscientos prisioneros fueron capturados, y la derrota militar de la agresión fue contundente. Girón, como se conoce en Cuba, fue la primera gran derrota del imperialismo en América Latina, consolidó a la Revolución y demostró la fuerza del pueblo en armas, apenas setenta y dos horas después de proclamado el socialismo.
    TXT
  },
  "Creación de los CDR" => {
    significance: "Los CDR organizan al pueblo en cada cuadra.",
    description: <<~TXT
      En el otoño de 1961, mientras se libraba la guerra contra las bandas contrarrevolucionarias financiadas desde el exterior, el gobierno revolucionario necesitaba un instrumento de vigilancia y movilización popular en las ciudades. El 28 de septiembre de 1961, en un acto multitudinario, Fidel Castro anunció la creación de los Comités de Defensa de la Revolución.
      Los CDR se organizaron en cada cuadra, manzana y barrio: sus funciones incluían la vigilancia revolucionaria contra el sabotaje, la movilización para las tareas del país, la alfabetización, las donaciones de sangre y la organización de la comunidad. Con el tiempo se convirtieron en la organización de masas más amplia de Cuba, con millones de miembros.
      Los CDR cambiaron la vida de los barrios cubanos: llevaron la participación política y social a cada esquina, y se convirtieron en el símbolo de la vigilancia popular. Su creación marcó la institucionalización del poder revolucionario y la extensión de la Revolución a la vida cotidiana de todos los ciudadanos.
    TXT
  },
  "Embargo de EE.UU." => {
    significance: "El bloqueo económico más largo de la historia.",
    description: <<~TXT
      La hostilidad de Estados Unidos contra Cuba se había expresado desde 1959 con la reducción de la cuota azucarera y el recorte de los créditos. Tras el fracaso de la invasión de Girón, el gobierno de John F. Kennedy decidió pasar a la acción económica total: el 3 de febrero de 1962 decretó el bloqueo comercial absoluto contra la isla, vigente a partir del 7 de febrero.
      La medida prohibió todo el comercio entre ambos países, congeló los bienes cubanos en territorio norteamericano y prohibió la venta de alimentos y medicinas. La Orden Ejecutiva convirtió a Cuba en el único país del mundo sometido a un cerco económico de esa magnitud, complementado después con la presión sobre terceros países y organismos internacionales.
      El bloqueo, que dura ya más de seis décadas, ha costado a Cuba miles de millones de dólares y ha sido condenado año tras año por la Asamblea General de las Naciones Unidas. Lejos de doblegar a la Revolución, se convirtió en el símbolo de la resistencia cubana y en el argumento de la unidad nacional frente a la agresión externa.
    TXT
  },
  "Crisis de los Misiles" => {
    significance: "El mundo al borde de la guerra nuclear.",
    description: <<~TXT
      En octubre de 1962, la alianza entre Cuba y la Unión Soviética alcanzó su punto más crítico: el gobierno de Nikita Jruschov instaló en la isla misiles nucleares con el objetivo de disuadir una nueva invasión norteamericana. El 16 de octubre, aviones espías estadounidenses fotografiaron las rampas en construcción, y la Casa Blanca activó la maquinaria de guerra.
      Durante trece días, el mundo estuvo al borde de la guerra nuclear. Kennedy decretó un bloqueo naval sobre la isla, movilizó tropas y exigió la retirada de los misiles; Jruschov mantuvo la tensión mientras negociaba en secreto; Cuba, bajo la amenaza de una invasión inminente, movilizó a su pueblo en armas.
      La crisis se resolvió el 28 de octubre: la URSS retiró los misiles a cambio del compromiso norteamericano de no invadir Cuba y de la retirada de los misiles estadounidenses de Turquía. La Revolución sobrevivió a su prueba más dura: Cuba obtuvo garantías de seguridad, el mundo respiró y la crisis dejó como lección que la soberanía de la isla se había convertido en una cuestión global.
    TXT
  },
  "Fin de la Crisis de los Misiles" => {
    significance: "Los misiles se retiran y la Revolución sobrevive.",
    description: <<~TXT
      El 28 de octubre de 1962, la Unión Soviética aceptó retirar los misiles de Cuba, cerrando los trece días de máxima tensión de la Guerra Fría. El acuerdo entre Kennedy y Jruschov incluía el compromiso de Estados Unidos de no invadir la isla y la retirada silenciosa de los misiles estadounidenses de Turquía.
      Para Cuba, el fin de la crisis fue un desenlace amargo: la decisión se tomó sin consultar al gobierno revolucionario, y la isla quedó expuesta a las consecuencias de un acuerdo entre las superpotencias. Sin embargo, la garantía de no agresión y la consolidación del balance estratégico aseguraron la supervivencia de la Revolución en el momento de mayor peligro de su historia.
      La crisis redefinió el mapa de la Guerra Fría: estableció el "equilibrio del terror", obligó a las superpotencias a establecer el teléfono rojo y confirmó que la Revolución Cubana era un actor con el que había que contar. Para el pueblo cubano, la lección fue clara: la soberanía se había ganado con el sacrificio y la firmeza, y la Revolución había resistido la prueba más dura.
    TXT
  },
  "Segunda Ley de Reforma Agraria" => {
    significance: "El estado asume toda la tierra cultivable.",
    description: <<~TXT
      La primera reforma agraria de 1959 había entregado tierras a los campesinos y roto el latifundio, pero el desarrollo del modelo socialista requería un paso más: integrar la agricultura a la planificación central. El 3 de octubre de 1963, el gobierno revolucionario dictó la Segunda Ley de Reforma Agraria.
      La ley fijó en 67 hectáreas el límite máximo de la propiedad privada, expropiando las tierras que excedieran ese límite: se trataba de la pequeña y mediana burguesía agraria y de las fincas que aún no estaban en manos del estado. El resultado fue que la casi totalidad de la tierra cultivable del país pasó a manos del sector estatal.
      La Segunda Ley completó la transformación del campo cubano: la agricultura quedó bajo la dirección estatal, con granjas estatales y cooperativas organizadas en planes centrales. La medida radicalizó el proceso, eliminó las bases económicas de la burguesía rural y consolidó el modelo socialista de producción, a la vez que agudizó la crisis de la economía cubana en los años siguientes.
    TXT
  },
  "Creación del Partido Comunista de Cuba" => {
    significance: "Nace el Partido Comunista de Cuba.",
    description: <<~TXT
      Desde el triunfo de la Revolución, la dirección del proceso había estado integrada por varias organizaciones —el Movimiento 26 de Julio, el Partido Socialista Popular y el Directorio Revolucionario—, unificadas en la práctica pero no en la estructura. La construcción de una organización única era un paso necesario para institucionalizar el poder revolucionario.
      El 3 de octubre de 1965 se constituyó oficialmente el Partido Comunista de Cuba: las organizaciones históricas se fusionaron en una sola, con un Comité Central integrado por los principales dirigentes de la Revolución y con Fidel Castro como Primer Secretario. El acto de constitución se celebró en La Habana, en un ambiente de definición ideológica.
      La creación del Partido dio al país la dirección política unificada que necesitaba el proceso: centralizó la toma de decisiones, definió la línea ideológica del socialismo cubano y se convirtió en el instrumento de institucionalización de la Revolución. Con los años, el Partido Comunista de Cuba se consolidó como la fuerza rectora del estado y de la sociedad cubana.
    TXT
  },
  "Muerte del Che Guevara" => {
    significance: "Cae el Che en Bolivia: mártir del internacionalismo.",
    description: <<~TXT
      En 1966, el Che Guevara abandonó sus responsabilidades en Cuba para llevar la lucha revolucionaria a otros pueblos del continente. Tras una frustrada experiencia en el Congo, se instaló en Bolivia, donde organizó una guerrilla en la selva del sudeste del país con la idea de crear un foco revolucionario para América del Sur.
      La guerrilla boliviana, aislada y sin apoyo de la población local, fue cercada por el ejército boliviano con asesoramiento de la CIA. El 8 de octubre de 1967, el Che fue herido y capturado en la Quebrada del Yuro; al día siguiente, 9 de octubre, fue ejecutado por orden del alto mando boliviano, en la escuela de La Higuera.
      La muerte del Che lo convirtió en un mito universal: su figura pasó a simbolizar el ideal revolucionario y el internacionalismo para millones de personas en todo el mundo. Sus restos, ocultos durante décadas, fueron hallados en 1997 y repatriados a Cuba, donde descansan en Santa Clara junto a los combatientes que liberaron la ciudad. Su legado sigue vivo en la memoria y la cultura de los pueblos.
    TXT
  }
}

# Alias: títulos duplicados con redacción distinta -> título canónico del catálogo
ALIASES = {
  "primera ley de reforma agraria" => "Ley de Reforma Agraria",
  "huelga general del 9 de abril" => "Huelga General Revolucionaria",
  "alfabetizacion campana nacional" => "Campaña Nacional de Alfabetización",
  "proclamacion del caracter socialista" => "Carácter socialista de la Revolución",
  "invasion de bahia de cochinos playa giron" => "Invasión de Bahía de Cochinos",
  "nacionalizaciones de octubre" => "Nacionalizaciones"
}.freeze

def canonical(t)
  norm(ALIASES.fetch(norm(t), t))
end

puts "=== Argumentación de eventos ==="
normalized = EVENTS.transform_keys { |k| norm(k) }
merged = 0
filled = 0

# 1) Unifica duplicados por título canónico (conserva el registro de mayor descripción)
Event.order(:event_date).group_by { |e| canonical(e.title) }.each do |key, group|
  next if group.size == 1
  group.sort_by! { |e| -(e.description.to_s.length) }
  keep, *rest = group
  rest.each do |dup|
    puts "  [merge] '#{dup.title}' -> '#{keep.title}' (id #{dup.id} se elimina)"
    dup.destroy
    merged += 1
  end
end

# 2) Rellena la argumentación
Event.find_each do |e|
  entry = normalized[canonical(e.title)]
  unless entry
    puts "  [SIN DATOS] '#{e.title}' no está en el catálogo"
    next
  end
  e.update!(description: entry[:description].strip, significance: entry[:significance])
  filled += 1
end

# 3) Corrección histórica de Radio Rebelde (real: 24-feb-1958)
rr = Event.find_by(title: "Creación de Radio Rebelde")
if rr && rr.event_date != Date.new(1958, 2, 24)
  puts "  [fecha] Radio Rebelde: #{rr.event_date} -> 1958-02-24"
  rr.update!(event_date: Date.new(1958, 2, 24))
end

puts "=== Resultado: #{filled} eventos argumentados, #{merged} duplicados fusionados, #{Event.count} eventos totales ==="
