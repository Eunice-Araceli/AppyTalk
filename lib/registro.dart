import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'modelo.dart';

class ActividadRegistro {
  final String id;
  final String emoji;
  final String titulo;
  final String descripcion;
  final int actual;
  final int meta;

  const ActividadRegistro({
    required this.id,
    required this.emoji,
    required this.titulo,
    required this.descripcion,
    required this.actual,
    required this.meta,
  });

  double get progreso => meta <= 0 ? 0.0 : (actual / meta).clamp(0.0, 1.0);

  int get porcentaje => (progreso * 100).round();

  bool get completada => actual >= meta && meta > 0;
}

class ResumenTelemetriaMes {
  final String claveMes;
  final String claveSemana;
  final String ultimaVezTexto;
  final int palabrasNuevas;
  final int oracionesCount;
  final int minutosTotalesMes;
  final int minutosSemanaActual;
  final int rachaDias;
  final int numerosCount;
  final int palabrasSeccionCount;
  final Map<String, int> clicsPorCategoria;
  final Map<String, int> conteoOraciones;
  final Map<String, int> conteoSocioemocional;
  final int clicsSemanaActual;
  final int oracionesSemanaActual;
  final int palabrasNuevasSemanaActual;
  final int numerosSemanaActual;
  final int palabrasSeccionSemanaActual;
  final Set<String> categoriasSemanaActual;
  final Set<String> oracionesUnicasSemanaActual;

  const ResumenTelemetriaMes({
    required this.claveMes,
    required this.claveSemana,
    required this.ultimaVezTexto,
    required this.palabrasNuevas,
    required this.oracionesCount,
    required this.minutosTotalesMes,
    required this.minutosSemanaActual,
    required this.rachaDias,
    required this.numerosCount,
    required this.palabrasSeccionCount,
    required this.clicsPorCategoria,
    required this.conteoOraciones,
    this.conteoSocioemocional = const {},
    required this.clicsSemanaActual,
    required this.oracionesSemanaActual,
    required this.palabrasNuevasSemanaActual,
    required this.numerosSemanaActual,
    required this.palabrasSeccionSemanaActual,
    this.categoriasSemanaActual = const {},
    this.oracionesUnicasSemanaActual = const {},
  });

  Map<String, dynamic> toJson() {
    return {
      'claveMes': claveMes,
      'claveSemana': claveSemana,
      'ultimaVezTexto': ultimaVezTexto,
      'palabrasNuevas': palabrasNuevas,
      'oracionesCount': oracionesCount,
      'minutosTotalesMes': minutosTotalesMes,
      'minutosSemanaActual': minutosSemanaActual,
      'rachaDias': rachaDias,
      'numerosCount': numerosCount,
      'palabrasSeccionCount': palabrasSeccionCount,
      'clicsPorCategoria': clicsPorCategoria,
      'conteoOraciones': conteoOraciones,
      'conteoSocioemocional': conteoSocioemocional,
      'clicsSemanaActual': clicsSemanaActual,
      'oracionesSemanaActual': oracionesSemanaActual,
      'palabrasNuevasSemanaActual': palabrasNuevasSemanaActual,
      'numerosSemanaActual': numerosSemanaActual,
      'palabrasSeccionSemanaActual': palabrasSeccionSemanaActual,
      'categoriasSemanaActual': categoriasSemanaActual.toList(),
      'oracionesUnicasSemanaActual': oracionesUnicasSemanaActual.toList(),
    };
  }

  factory ResumenTelemetriaMes.fromJson(
      Map<String, dynamic> json, {
        required String fallbackMes,
        required String fallbackSemana,
      }) {
    final rawCats = (json['clicsPorCategoria'] as Map?) ?? {};
    final clicsCats = <String, int>{};
    for (final entry in rawCats.entries) {
      final catNormalizada = TelemetriaService._normalizarCategoriaPrincipal(
        entry.key.toString(),
      );
      final valor = (entry.value as num?)?.toInt() ?? 0;
      clicsCats[catNormalizada] = (clicsCats[catNormalizada] ?? 0) + valor;
    }

    final rawOraciones = (json['conteoOraciones'] as Map?) ?? {};
    final oracionesMap = <String, int>{
      for (final entry in rawOraciones.entries)
        entry.key.toString(): (entry.value as num?)?.toInt() ?? 0,
    };

    final rawSocio = (json['conteoSocioemocional'] as Map?) ?? {};
    final socioMap = <String, int>{
      for (final entry in rawSocio.entries)
        entry.key.toString().trim().toUpperCase():
        (entry.value as num?)?.toInt() ?? 0,
    };

    final rawCatsSem = (json['categoriasSemanaActual'] as List?) ?? const [];
    final catsSem = rawCatsSem
        .map(
          (e) => TelemetriaService._normalizarCategoriaPrincipal(e.toString()),
    )
        .where((e) => e.isNotEmpty)
        .toSet();

    final rawOracSem = (json['oracionesUnicasSemanaActual'] as List?) ?? const [];
    final oracSem = rawOracSem
        .map((e) => e.toString().trim().toUpperCase())
        .where((e) => e.isNotEmpty)
        .toSet();

    return ResumenTelemetriaMes(
      claveMes: (json['claveMes'] as String?) ?? fallbackMes,
      claveSemana: (json['claveSemana'] as String?) ?? fallbackSemana,
      ultimaVezTexto:
      (json['ultimaVezTexto'] as String?) ?? 'Aún sin sesiones previas',
      palabrasNuevas: (json['palabrasNuevas'] as num?)?.toInt() ?? 0,
      oracionesCount: (json['oracionesCount'] as num?)?.toInt() ?? 0,
      minutosTotalesMes: (json['minutosTotalesMes'] as num?)?.toInt() ?? 0,
      minutosSemanaActual: (json['minutosSemanaActual'] as num?)?.toInt() ?? 0,
      rachaDias: (json['rachaDias'] as num?)?.toInt() ?? 0,
      numerosCount: (json['numerosCount'] as num?)?.toInt() ?? 0,
      palabrasSeccionCount: (json['palabrasSeccionCount'] as num?)?.toInt() ?? 0,
      clicsPorCategoria: clicsCats,
      conteoOraciones: oracionesMap,
      conteoSocioemocional: socioMap,
      clicsSemanaActual: (json['clicsSemanaActual'] as num?)?.toInt() ?? 0,
      oracionesSemanaActual: (json['oracionesSemanaActual'] as num?)?.toInt() ?? 0,
      palabrasNuevasSemanaActual:
      (json['palabrasNuevasSemanaActual'] as num?)?.toInt() ?? 0,
      numerosSemanaActual: (json['numerosSemanaActual'] as num?)?.toInt() ?? 0,
      palabrasSeccionSemanaActual:
      (json['palabrasSeccionSemanaActual'] as num?)?.toInt() ?? 0,
      categoriasSemanaActual: catsSem,
      oracionesUnicasSemanaActual: oracSem,
    );
  }

  ResumenTelemetriaMes copyWith({
    String? claveMes,
    String? claveSemana,
    String? ultimaVezTexto,
    int? palabrasNuevas,
    int? oracionesCount,
    int? minutosTotalesMes,
    int? minutosSemanaActual,
    int? rachaDias,
    int? numerosCount,
    int? palabrasSeccionCount,
    Map<String, int>? clicsPorCategoria,
    Map<String, int>? conteoOraciones,
    Map<String, int>? conteoSocioemocional,
    int? clicsSemanaActual,
    int? oracionesSemanaActual,
    int? palabrasNuevasSemanaActual,
    int? numerosSemanaActual,
    int? palabrasSeccionSemanaActual,
    Set<String>? categoriasSemanaActual,
    Set<String>? oracionesUnicasSemanaActual,
  }) {
    return ResumenTelemetriaMes(
      claveMes: claveMes ?? this.claveMes,
      claveSemana: claveSemana ?? this.claveSemana,
      ultimaVezTexto: ultimaVezTexto ?? this.ultimaVezTexto,
      palabrasNuevas: palabrasNuevas ?? this.palabrasNuevas,
      oracionesCount: oracionesCount ?? this.oracionesCount,
      minutosTotalesMes: minutosTotalesMes ?? this.minutosTotalesMes,
      minutosSemanaActual: minutosSemanaActual ?? this.minutosSemanaActual,
      rachaDias: rachaDias ?? this.rachaDias,
      numerosCount: numerosCount ?? this.numerosCount,
      palabrasSeccionCount: palabrasSeccionCount ?? this.palabrasSeccionCount,
      clicsPorCategoria: clicsPorCategoria ?? this.clicsPorCategoria,
      conteoOraciones: conteoOraciones ?? this.conteoOraciones,
      conteoSocioemocional: conteoSocioemocional ?? this.conteoSocioemocional,
      clicsSemanaActual: clicsSemanaActual ?? this.clicsSemanaActual,
      oracionesSemanaActual: oracionesSemanaActual ?? this.oracionesSemanaActual,
      palabrasNuevasSemanaActual:
      palabrasNuevasSemanaActual ?? this.palabrasNuevasSemanaActual,
      numerosSemanaActual: numerosSemanaActual ?? this.numerosSemanaActual,
      palabrasSeccionSemanaActual:
      palabrasSeccionSemanaActual ?? this.palabrasSeccionSemanaActual,
      categoriasSemanaActual:
      categoriasSemanaActual ?? this.categoriasSemanaActual,
      oracionesUnicasSemanaActual:
      oracionesUnicasSemanaActual ?? this.oracionesUnicasSemanaActual,
    );
  }
}

class TelemetriaService {
  TelemetriaService._();

  static const String _prefKeyResumenes = 'telemetria_resumenes_mes_v1';
  static const String _prefKeyPalabrasVistas = 'telemetria_palabras_vistas_v1';
  static const String _prefKeyDiasActivos = 'telemetria_dias_activos_v1';

  static final ValueNotifier<int> versionDatos = ValueNotifier<int>(0);

  static SharedPreferences? _prefs;
  static Future<void>? _inicializandoFuture;
  static bool _cargado = false;

  static final Map<String, ResumenTelemetriaMes> _cacheMeses = {};
  static final Set<String> _palabrasAprendidas = {};
  static final Set<String> _diasActivos = {};
  static DateTime? _inicioSesionActual;
  static double _segundosAcumuladosSesion = 0;

  static const Set<String> _palabrasSocioemocionalesConocidas = {
    // emociones.json
    'FELIZ',
    'TRISTE',
    'ENOJADO',
    'SORPRENDIDO',
    'ASUSTADO',
    'TRANQUILO',
    'FRUSTRADO',
    'ABURRIDO',
    // estados.json
    'CALOR',
    'FRÍO',
    'FRIO',
    'LLENO',
    'HAMBRE',
    'SUEÑO',
    'COMEZÓN',
    'COMEZON',
    'SUCIO',
    'LIMPIO',
  };

  static const Set<String> _subcategoriasSocioemocionales = {
    'EMOCIONES',
    'EMOCION',
    'EMOCIÓN',
    'POSITIVAS',
    'NEGATIVAS',
    'NEUTRAS',
    'ESTADOS',
    'ESTADO',
    'SENSACIONES TÉRMICAS',
    'SENSACIONES TERMICAS',
    'FISIOLÓGICOS',
    'FISIOLOGICOS',
    'FÍSICOS',
    'FISICOS',
  };

  static void _notificarCambio() {
    versionDatos.value = versionDatos.value + 1;
  }

  static String claveMesActual([DateTime? fecha]) {
    final f = fecha ?? DateTime.now();
    final mes = f.month.toString().padLeft(2, '0');
    return '${f.year}-$mes';
  }

  static String claveSemanaActual([DateTime? fecha]) {
    final f = fecha ?? DateTime.now();
    final inicioAno = DateTime(f.year, 1, 1);
    final diasTranscurridos = f.difference(inicioAno).inDays;
    final numeroSemana = ((diasTranscurridos + inicioAno.weekday - 1) ~/ 7) + 1;
    final semStr = numeroSemana.toString().padLeft(2, '0');
    return '${f.year}-S$semStr';
  }

  static String _claveDia(DateTime fecha) {
    final m = fecha.month.toString().padLeft(2, '0');
    final d = fecha.day.toString().padLeft(2, '0');
    return '${fecha.year}-$m-$d';
  }

  static String _formatearFechaCorta(DateTime fecha) {
    final d = fecha.day.toString().padLeft(2, '0');
    final m = fecha.month.toString().padLeft(2, '0');
    final h = fecha.hour.toString().padLeft(2, '0');
    final min = fecha.minute.toString().padLeft(2, '0');
    return 'Última sesión: $d/$m/${fecha.year} a las $h:$min';
  }

  static int _diasActivosEnSemana(DateTime fecha) {
    final lunes = fecha.subtract(Duration(days: fecha.weekday - 1));
    final inicioSemana = DateTime(lunes.year, lunes.month, lunes.day);
    final finSemana = inicioSemana.add(const Duration(days: 7));

    int count = 0;
    for (final d in _diasActivos) {
      final partes = d.split('-');
      if (partes.length != 3) continue;
      final y = int.tryParse(partes[0]);
      final m = int.tryParse(partes[1]);
      final dia = int.tryParse(partes[2]);
      if (y == null || m == null || dia == null) continue;
      final dt = DateTime(y, m, dia);
      if (!dt.isBefore(inicioSemana) && dt.isBefore(finSemana)) {
        count++;
      }
    }
    return count;
  }

  /// Normaliza cualquier categoría, subcategoría o carpeta de los JSON
  /// hacia su categoría principal en la app.
  static String _normalizarCategoriaPrincipal(String raw) {
    final limpia = raw.trim().toUpperCase();
    if (limpia.isEmpty) return 'OBJETOS';

    const mapaCategoriasPrincipales = <String, String>{
      // Categorías principales directas
      'SUJETOS': 'SUJETOS',
      'VERBOS': 'VERBOS',
      'OBJETOS': 'OBJETOS',
      'LUGARES': 'LUGARES',
      'EMOCIONES': 'EMOCIONES',
      'ADJETIVOS': 'ADJETIVOS',

      // SUJETOS
      'SUJETO': 'SUJETOS',
      'PRONOMBRE': 'SUJETOS',
      'PRONOMBRES': 'SUJETOS',
      'PRONOMBRES PERSONALES': 'SUJETOS',
      'FAMILIA': 'SUJETOS',
      'INTEGRANTES': 'SUJETOS',
      'PROFESIONES': 'SUJETOS',
      'PROFESION': 'SUJETOS',
      'PROFESIÓN': 'SUJETOS',

      // VERBOS
      'VERBO': 'VERBOS',
      'REGULAR': 'VERBOS',
      'IRREGULAR': 'VERBOS',

      // LUGARES
      'LUGAR': 'LUGARES',
      'COMERCIO': 'LUGARES',
      'ENTRETENIMIENTO': 'LUGARES',
      'ALIMENTACIÓN': 'LUGARES',
      'ALIMENTACION': 'LUGARES',
      'RECREACIÓN': 'LUGARES',
      'RECREACION': 'LUGARES',
      'EDUCACIÓN': 'LUGARES',
      'EDUCACION': 'LUGARES',

      // EMOCIONES y ESTADOS
      'EMOCION': 'EMOCIONES',
      'EMOCIÓN': 'EMOCIONES',
      'POSITIVAS': 'EMOCIONES',
      'NEGATIVAS': 'EMOCIONES',
      'NEUTRAS': 'EMOCIONES',
      'ESTADOS': 'EMOCIONES',
      'ESTADO': 'EMOCIONES',
      'SENSACIONES TÉRMICAS': 'EMOCIONES',
      'SENSACIONES TERMICAS': 'EMOCIONES',
      'FISIOLÓGICOS': 'EMOCIONES',
      'FISIOLOGICOS': 'EMOCIONES',
      'FÍSICOS': 'EMOCIONES',
      'FISICOS': 'EMOCIONES',

      // ADJETIVOS y COLORES
      'ADJETIVO': 'ADJETIVOS',
      'COLORES': 'ADJETIVOS',
      'COLOR': 'ADJETIVOS',
      'CALIFICATIVOS': 'ADJETIVOS',

      // OBJETOS
      'SUSTANTIVO': 'OBJETOS',
      'DISPOSITIVOS': 'OBJETOS',
      'ELECTRÓNICOS': 'OBJETOS',
      'ELECTRONICOS': 'OBJETOS',
      'ACCESORIOS': 'OBJETOS',
      'CABEZA Y ROSTRO': 'OBJETOS',
      'JOYERÍA Y BISUTERÍA': 'OBJETOS',
      'JOYERIA Y BISUTERIA': 'OBJETOS',
      'CUELLO Y CUERPO': 'OBJETOS',
      'BOLSOS Y TRANSPORTE': 'OBJETOS',
      'CABELLO': 'OBJETOS',
      'OTROS': 'OBJETOS',
      'ANIMALES': 'OBJETOS',
      'MARINOS': 'OBJETOS',
      'TERRESTRES': 'OBJETOS',
      'AÉREOS': 'OBJETOS',
      'AEREOS': 'OBJETOS',
      'CASA': 'OBJETOS',
      'CUARTO': 'OBJETOS',
      'BAÑO': 'OBJETOS',
      'SALA': 'OBJETOS',
      'COCINA': 'OBJETOS',
      'PATIO': 'OBJETOS',
      'COMIDA': 'OBJETOS',
      'FRUTAS': 'OBJETOS',
      'VERDURAS': 'OBJETOS',
      'BEBIDAS': 'OBJETOS',
      'POSTRES': 'OBJETOS',
      'ORIGEN ANIMAL': 'OBJETOS',
      'ORIGEN_ANIMAL': 'OBJETOS',
      'COMIDA RÁPIDA': 'OBJETOS',
      'COMIDA RAPIDA': 'OBJETOS',
      'COMIDA_RAPIDA': 'OBJETOS',
      'PLATILLOS': 'OBJETOS',
      'DEPORTES': 'OBJETOS',
      'DEPORTES DE EQUIPO': 'OBJETOS',
      'DEPORTES DE RAQUETA': 'OBJETOS',
      'DEPORTES ACUÁTICOS': 'OBJETOS',
      'DEPORTES ACUATICOS': 'OBJETOS',
      'ATLETISMO Y RESISTENCIA': 'OBJETOS',
      'GIMNASIA Y EXPRESIÓN': 'OBJETOS',
      'GIMNASIA Y EXPRESION': 'OBJETOS',
      'ARTES MARCIALES Y COMBATE': 'OBJETOS',
      'DEPORTES INDIVIDUALES Y DE RUEDAS': 'OBJETOS',
      'DEPORTES INDIVIDUALES Y DE PRECISIÓN': 'OBJETOS',
      'DEPORTES INDIVIDUALES Y DE PRECISION': 'OBJETOS',
      'DEPORTES EXTREMOS Y DE MONTAÑA': 'OBJETOS',
      'DEPORTES EXTREMOS Y DE MONTANA': 'OBJETOS',
      'FITNESS Y BIENESTAR': 'OBJETOS',
      'PLANTAS': 'OBJETOS',
      'SOL': 'OBJETOS',
      'SOMBRA': 'OBJETOS',
      'SEMISOMBRA': 'OBJETOS',
      'ROPA': 'OBJETOS',
      'JUGUETES': 'OBJETOS',
      'HERRAMIENTAS': 'OBJETOS',
      'INSTRUMENTOS': 'OBJETOS',
      'DISPOSITIVO': 'OBJETOS',
      'UTILES': 'OBJETOS',
      'ÚTILES': 'OBJETOS',
      'ESCRITURA': 'OBJETOS',
      'CORRECCIÓN': 'OBJETOS',
      'CORRECCION': 'OBJETOS',
      'ACCESORIOS ESCOLARES': 'OBJETOS',
      'ARTE': 'OBJETOS',
      'PAPELERÍA': 'OBJETOS',
      'PAPELERIA': 'OBJETOS',
      'MANUALIDADES': 'OBJETOS',
      'MEDICIÓN': 'OBJETOS',
      'MEDICION': 'OBJETOS',
      'TRANSPORTE': 'OBJETOS',
      'TRANSPORTES': 'OBJETOS',
      'TERRESTRE': 'OBJETOS',
      'PÚBLICO': 'OBJETOS',
      'PUBLICO': 'OBJETOS',
      'AÉREO': 'OBJETOS',
      'AEREO': 'OBJETOS',
      'MARÍTIMO': 'OBJETOS',
      'MARITIMO': 'OBJETOS',
      'LETRAS': 'OBJETOS',
      'LETRA': 'OBJETOS',
      'ABECEDARIO': 'OBJETOS',
      'VOCALES': 'OBJETOS',
      'CONSONANTES': 'OBJETOS',
      'NUMEROS': 'OBJETOS',
      'NÚMEROS': 'OBJETOS',
      'NUMERO': 'OBJETOS',
      'NÚMERO': 'OBJETOS',
      'NATURALES': 'OBJETOS',
      'DECENAS': 'OBJETOS',
      'CENTENAS': 'OBJETOS',
    };

    return mapaCategoriasPrincipales[limpia] ?? limpia;
  }

  static String _inferirCategoriaDesdeImagen(String imagenUrl) {
    final ruta = imagenUrl.trim().toUpperCase();
    if (ruta.isEmpty) return '';

    if (ruta.contains('/VERBOS/')) {
      return 'VERBOS';
    }
    if (ruta.contains('/EMOCIONES/') || ruta.contains('/ESTADOS/')) {
      return 'EMOCIONES';
    }
    if (ruta.contains('/COLORES/')) {
      return 'ADJETIVOS';
    }
    if (ruta.contains('/LUGARES/')) {
      return 'LUGARES';
    }
    if (ruta.contains('/SUJETOS/') ||
        ruta.contains('/FAMILIA/') ||
        ruta.contains('/PROFESIONES/')) {
      return 'SUJETOS';
    }
    if (ruta.contains('/DISPOSITIVOS/') ||
        ruta.contains('/ACCESORIOS/') ||
        ruta.contains('/ANIMALES/') ||
        ruta.contains('/CASA/') ||
        ruta.contains('/BAÑO/') ||
        ruta.contains('/SALA/') ||
        ruta.contains('/COCINA/') ||
        ruta.contains('/PATIO/') ||
        ruta.contains('/FRUTAS/') ||
        ruta.contains('/VERDURAS/') ||
        ruta.contains('/BEBIDAS/') ||
        ruta.contains('/POSTRES/') ||
        ruta.contains('/ORIGEN_ANIMAL/') ||
        ruta.contains('/COMIDA_RAPIDA/') ||
        ruta.contains('/PLATILLOS/') ||
        ruta.contains('/DEPORTES/') ||
        ruta.contains('/ROPA/') ||
        ruta.contains('/HERRAMIENTAS/') ||
        ruta.contains('/INSTRUMENTOS/') ||
        ruta.contains('/JUGUETES/') ||
        ruta.contains('/LETRAS/') ||
        ruta.contains('/NUMEROS/') ||
        ruta.contains('/DECENAS/') ||
        ruta.contains('/CENTENAS/') ||
        ruta.contains('/PLANTAS/') ||
        ruta.contains('/TRANSPORTES/') ||
        ruta.contains('/TRANSPORTE/') ||
        ruta.contains('/UTILES/')) {
      return 'OBJETOS';
    }

    return '';
  }

  static String _obtenerCategoriaPrincipal(Pictograma pictograma) {
    final etiUpper = pictograma.etiqueta.trim().toUpperCase();
    if (_palabrasSocioemocionalesConocidas.contains(etiUpper)) {
      return 'EMOCIONES';
    }

    final tipoUpper = pictograma.tipoPalabra.trim().toUpperCase();
    if (tipoUpper == 'VERBO' || tipoUpper == 'VERBOS') {
      return 'VERBOS';
    }
    if (tipoUpper == 'PRONOMBRE' || tipoUpper == 'PRONOMBRES') {
      return 'SUJETOS';
    }

    final desdeImagen = _inferirCategoriaDesdeImagen(pictograma.imagenUrl);
    if (desdeImagen.isNotEmpty) {
      return desdeImagen;
    }

    final subNorm = _normalizarCategoriaPrincipal(pictograma.subcategoria);
    if (subNorm == 'EMOCIONES' ||
        subNorm == 'LUGARES' ||
        subNorm == 'SUJETOS' ||
        subNorm == 'VERBOS') {
      return subNorm;
    }

    final tipoNorm = _normalizarCategoriaPrincipal(pictograma.tipoPalabra);
    if (tipoNorm == 'VERBOS' ||
        tipoNorm == 'SUJETOS' ||
        tipoNorm == 'LUGARES' ||
        tipoNorm == 'EMOCIONES') {
      return tipoNorm;
    }

    if (_subcategoriasSocioemocionales
        .contains(pictograma.subcategoria.trim().toUpperCase())) {
      return 'EMOCIONES';
    }

    if (subNorm.isNotEmpty && subNorm != 'OBJETOS') {
      return subNorm;
    }

    return tipoNorm;
  }

  static bool _esSocioemocional(
      Pictograma pictograma,
      String categoriaPrincipal,
      ) {
    if (categoriaPrincipal == 'EMOCIONES') {
      return true;
    }
    final subUpper = pictograma.subcategoria.trim().toUpperCase();
    final etiUpper = pictograma.etiqueta.trim().toUpperCase();

    return _subcategoriasSocioemocionales.contains(subUpper) ||
        _palabrasSocioemocionalesConocidas.contains(etiUpper);
  }

  static String _etiquetaSocioemocional(Pictograma pictograma) {
    final eti = pictograma.etiqueta.trim().toUpperCase();
    if (eti.isNotEmpty) {
      return eti;
    }

    final sub = pictograma.subcategoria.trim().toUpperCase();
    return sub.isNotEmpty ? sub : 'SOCIOEMOCIONAL';
  }

  static Future<void> inicializar() async {
    if (_cargado && _prefs != null) {
      _asegurarMesCargado(claveMesActual());
      return;
    }

    if (_inicializandoFuture != null) {
      await _inicializandoFuture;
      _asegurarMesCargado(claveMesActual());
      return;
    }

    _inicializandoFuture = _cargarDesdePrefs();
    try {
      await _inicializandoFuture;
    } finally {
      _inicializandoFuture = null;
    }
  }

  static Future<void> _cargarDesdePrefs() async {
    _prefs ??= await SharedPreferences.getInstance();

    final rawPalabras = _prefs?.getStringList(_prefKeyPalabrasVistas) ?? [];
    _palabrasAprendidas
      ..clear()
      ..addAll(rawPalabras.map((e) => e.trim().toUpperCase()));

    final rawDias = _prefs?.getStringList(_prefKeyDiasActivos) ?? [];
    _diasActivos
      ..clear()
      ..addAll(rawDias);

    final rawJson = _prefs?.getString(_prefKeyResumenes);
    _cacheMeses.clear();

    if (rawJson != null && rawJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawJson);
        if (decoded is Map) {
          for (final entry in decoded.entries) {
            final claveMes = entry.key.toString();
            if (entry.value is Map) {
              final mapData = Map<String, dynamic>.from(entry.value as Map);
              _cacheMeses[claveMes] = ResumenTelemetriaMes.fromJson(
                mapData,
                fallbackMes: claveMes,
                fallbackSemana: claveSemanaActual(),
              );
            }
          }
        }
      } catch (_) {}
    }

    _asegurarMesCargado(claveMesActual());
    _cargado = true;
    _notificarCambio();
  }

  static ResumenTelemetriaMes _asegurarMesCargado(String claveMes) {
    final semanaActual = claveSemanaActual();
    final existente = _cacheMeses[claveMes];

    if (existente == null) {
      final nuevo = ResumenTelemetriaMes(
        claveMes: claveMes,
        claveSemana: semanaActual,
        ultimaVezTexto: 'Sesión activa hoy',
        palabrasNuevas: 0,
        oracionesCount: 0,
        minutosTotalesMes: 0,
        minutosSemanaActual: 0,
        rachaDias: _diasActivos.length,
        numerosCount: 0,
        palabrasSeccionCount: 0,
        clicsPorCategoria: const {},
        conteoOraciones: const {},
        conteoSocioemocional: const {},
        clicsSemanaActual: 0,
        oracionesSemanaActual: 0,
        palabrasNuevasSemanaActual: 0,
        numerosSemanaActual: 0,
        palabrasSeccionSemanaActual: 0,
        categoriasSemanaActual: const {},
        oracionesUnicasSemanaActual: const {},
      );
      _cacheMeses[claveMes] = nuevo;
      return nuevo;
    }

    if (existente.claveSemana != semanaActual) {
      final actualizadoSemana = existente.copyWith(
        claveSemana: semanaActual,
        minutosSemanaActual: 0,
        clicsSemanaActual: 0,
        oracionesSemanaActual: 0,
        palabrasNuevasSemanaActual: 0,
        numerosSemanaActual: 0,
        palabrasSeccionSemanaActual: 0,
        categoriasSemanaActual: const {},
        oracionesUnicasSemanaActual: const {},
        conteoSocioemocional: const {},
        rachaDias: _diasActivos.length,
      );
      _cacheMeses[claveMes] = actualizadoSemana;
      return actualizadoSemana;
    }

    return existente;
  }

  static Future<void> _persistir() async {
    _prefs ??= await SharedPreferences.getInstance();
    final payload = <String, dynamic>{
      for (final entry in _cacheMeses.entries) entry.key: entry.value.toJson(),
    };
    await _prefs?.setString(_prefKeyResumenes, jsonEncode(payload));
    await _prefs?.setStringList(
      _prefKeyPalabrasVistas,
      _palabrasAprendidas.toList(),
    );
    await _prefs?.setStringList(_prefKeyDiasActivos, _diasActivos.toList());
    _notificarCambio();
  }

  static Future<void> iniciarSesion() async {
    await inicializar();
    final ahora = DateTime.now();
    _inicioSesionActual = ahora;
    _diasActivos.add(_claveDia(ahora));

    final mes = claveMesActual(ahora);
    final actual = _asegurarMesCargado(mes);
    _cacheMeses[mes] = actual.copyWith(
      ultimaVezTexto: _formatearFechaCorta(ahora),
      rachaDias: _diasActivos.length,
    );
    await _persistir();
  }

  static Future<void> pausarYGuardarSesion() async {
    await inicializar();
    final ahora = DateTime.now();
    if (_inicioSesionActual != null) {
      final deltaSegundos =
      ahora.difference(_inicioSesionActual!).inSeconds.clamp(0, 86400);
      _segundosAcumuladosSesion += deltaSegundos;
      _inicioSesionActual = ahora;
    }

    final minutosGanados = (_segundosAcumuladosSesion ~/ 60);
    if (minutosGanados > 0) {
      _segundosAcumuladosSesion -= minutosGanados * 60;
    }

    _diasActivos.add(_claveDia(ahora));
    final mes = claveMesActual(ahora);
    final actual = _asegurarMesCargado(mes);

    _cacheMeses[mes] = actual.copyWith(
      ultimaVezTexto: _formatearFechaCorta(ahora),
      minutosTotalesMes: actual.minutosTotalesMes + minutosGanados,
      minutosSemanaActual: actual.minutosSemanaActual + minutosGanados,
      rachaDias: _diasActivos.length,
    );

    await _persistir();
  }

  static Future<void> registrarClicPictograma(Pictograma pictograma) async {
    await inicializar();
    final ahora = DateTime.now();
    _diasActivos.add(_claveDia(ahora));

    final mes = claveMesActual(ahora);
    final actual = _asegurarMesCargado(mes);

    final categoriaPrincipal = _obtenerCategoriaPrincipal(pictograma);

    final palabraClave = pictograma.etiqueta.trim().toUpperCase();
    final esNueva =
        palabraClave.isNotEmpty && _palabrasAprendidas.add(palabraClave);

    final esNumero = pictograma.tipoPalabra.toUpperCase().contains('NUM') ||
        pictograma.subcategoria.toUpperCase().contains('NUM') ||
        pictograma.subcategoria.toUpperCase() == 'DECENAS' ||
        pictograma.subcategoria.toUpperCase() == 'CENTENAS' ||
        pictograma.subcategoria.toUpperCase() == 'NATURALES' ||
        double.tryParse(pictograma.etiqueta.trim()) != null;

    final nuevosClicsCat = Map<String, int>.from(actual.clicsPorCategoria);
    nuevosClicsCat[categoriaPrincipal] =
        (nuevosClicsCat[categoriaPrincipal] ?? 0) + 1;

    final nuevosSocio = Map<String, int>.from(actual.conteoSocioemocional);
    if (_esSocioemocional(pictograma, categoriaPrincipal)) {
      final claveSocio = _etiquetaSocioemocional(pictograma);
      nuevosSocio[claveSocio] = (nuevosSocio[claveSocio] ?? 0) + 1;
    }

    final nuevasCatsSem = Set<String>.from(actual.categoriasSemanaActual)
      ..add(categoriaPrincipal);

    _cacheMeses[mes] = actual.copyWith(
      ultimaVezTexto: _formatearFechaCorta(ahora),
      palabrasNuevas: actual.palabrasNuevas + (esNueva ? 1 : 0),
      palabrasNuevasSemanaActual:
      actual.palabrasNuevasSemanaActual + (esNueva ? 1 : 0),
      numerosCount: actual.numerosCount + (esNumero ? 1 : 0),
      palabrasSeccionCount: actual.palabrasSeccionCount + (esNumero ? 0 : 1),
      numerosSemanaActual: actual.numerosSemanaActual + (esNumero ? 1 : 0),
      palabrasSeccionSemanaActual:
      actual.palabrasSeccionSemanaActual + (esNumero ? 0 : 1),
      clicsPorCategoria: nuevosClicsCat,
      conteoSocioemocional: nuevosSocio,
      categoriasSemanaActual: nuevasCatsSem,
      clicsSemanaActual: actual.clicsSemanaActual + 1,
      rachaDias: _diasActivos.length,
    );

    await _persistir();
  }

  static Future<void> registrarOracion(String oracion) async {
    final limpia = oracion.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (limpia.isEmpty) return;

    await inicializar();
    final ahora = DateTime.now();
    _diasActivos.add(_claveDia(ahora));

    final mes = claveMesActual(ahora);
    final actual = _asegurarMesCargado(mes);

    final mayus = limpia.toUpperCase();
    final nuevasOraciones = Map<String, int>.from(actual.conteoOraciones);
    nuevasOraciones[mayus] = (nuevasOraciones[mayus] ?? 0) + 1;

    final nuevasOracSem = Set<String>.from(actual.oracionesUnicasSemanaActual)
      ..add(mayus);

    _cacheMeses[mes] = actual.copyWith(
      ultimaVezTexto: _formatearFechaCorta(ahora),
      oracionesCount: actual.oracionesCount + 1,
      oracionesSemanaActual: actual.oracionesSemanaActual + 1,
      conteoOraciones: nuevasOraciones,
      oracionesUnicasSemanaActual: nuevasOracSem,
      rachaDias: _diasActivos.length,
    );

    await _persistir();
  }

  static ResumenTelemetriaMes obtenerResumenMes(String claveMes) {
    return _asegurarMesCargado(claveMes);
  }

  static List<MapEntry<String, int>> obtenerTop5Oraciones(String claveMes) {
    final resumen = _asegurarMesCargado(claveMes);
    final ordenadas = resumen.conteoOraciones.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return ordenadas.take(5).toList();
  }

  static List<MapEntry<String, int>> obtenerTop4Categorias(String claveMes) {
    final resumen = _asegurarMesCargado(claveMes);
    final agrupadas = <String, int>{};

    for (final entry in resumen.clicsPorCategoria.entries) {
      final clavePrincipal = _normalizarCategoriaPrincipal(entry.key);
      agrupadas[clavePrincipal] =
          (agrupadas[clavePrincipal] ?? 0) + entry.value;
    }

    final ordenadas = agrupadas.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = ordenadas.take(4).toList();

    while (top.length < 4) {
      top.add(const MapEntry('SIN DATOS', 0));
    }
    return top;
  }

  static List<MapEntry<String, int>> obtenerTop4Socioemocionales(
      String claveMes,
      ) {
    final resumen = _asegurarMesCargado(claveMes);
    final ordenadas = resumen.conteoSocioemocional.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = ordenadas.take(4).toList();

    while (top.length < 4) {
      top.add(const MapEntry('SIN DATOS', 0));
    }
    return top;
  }

  static Map<String, double> obtenerRadarSocioemocional(String claveMes) {
    final top4 = obtenerTop4Socioemocionales(claveMes);
    final maxClics = top4
        .map((e) => e.value)
        .reduce((a, b) => a > b ? a : b)
        .clamp(1, 999999);

    return {
      for (final item in top4)
        item.key: (item.value / maxClics).clamp(0.0, 1.0),
    };
  }

  static List<ActividadRegistro> obtenerActividadesSemanales(String claveMes) {
    final r = _asegurarMesCargado(claveMes);
    final ahora = DateTime.now();
    final diasSemana = _diasActivosEnSemana(ahora);
    final seleccionesSemana = r.numerosSemanaActual + r.palabrasSeccionSemanaActual;

    return [
      ActividadRegistro(
        id: 'act_01',
        emoji: '🔤',
        titulo: 'PALABRAS NUEVAS SEMANALES',
        descripcion: 'Descubre palabras distintas esta semana',
        actual: r.palabrasNuevasSemanaActual,
        meta: 8,
      ),
      ActividadRegistro(
        id: 'act_02',
        emoji: '💬',
        titulo: 'ORACIONES EN VOZ ALTA',
        descripcion: 'Reproduce oraciones completas esta semana',
        actual: r.oracionesSemanaActual,
        meta: 6,
      ),
      ActividadRegistro(
        id: 'act_03',
        emoji: '👆',
        titulo: 'CLICS EN PICTOGRAMAS',
        descripcion: 'Selecciona pictogramas durante la semana',
        actual: r.clicsSemanaActual,
        meta: 20,
      ),
      ActividadRegistro(
        id: 'act_04',
        emoji: '⏱️',
        titulo: 'MINUTOS ACTIVOS SEMANALES',
        descripcion: 'Acumula minutos de práctica esta semana',
        actual: r.minutosSemanaActual,
        meta: 15,
      ),
      ActividadRegistro(
        id: 'act_05',
        emoji: '🔥',
        titulo: 'DÍAS ACTIVOS DE LA SEMANA',
        descripcion: 'Practica en distintos días de esta semana',
        actual: diasSemana,
        meta: 4,
      ),
      ActividadRegistro(
        id: 'act_06',
        emoji: '🔢',
        titulo: 'USO SEMANAL DE NÚMEROS',
        descripcion: 'Selecciona pictogramas numéricos esta semana',
        actual: r.numerosSemanaActual,
        meta: 6,
      ),
      ActividadRegistro(
        id: 'act_07',
        emoji: '📚',
        titulo: 'PALABRAS SEMANALES POR SECCIÓN',
        descripcion: 'Usa palabras de las secciones esta semana',
        actual: r.palabrasSeccionSemanaActual,
        meta: 12,
      ),
      ActividadRegistro(
        id: 'act_08',
        emoji: '🗂️',
        titulo: 'CATEGORÍAS EN LA SEMANA',
        descripcion: 'Explora distintas categorías esta semana',
        actual: r.categoriasSemanaActual.length,
        meta: 3,
      ),
      ActividadRegistro(
        id: 'act_09',
        emoji: '⭐',
        titulo: 'ORACIONES DISTINTAS SEMANALES',
        descripcion: 'Reproduce distintas frases esta semana',
        actual: r.oracionesUnicasSemanaActual.length,
        meta: 4,
      ),
      ActividadRegistro(
        id: 'act_10',
        emoji: '⏳',
        titulo: 'SESIÓN SEMANAL CONSTANTE',
        descripcion: 'Completa más minutos de práctica en la semana',
        actual: r.minutosSemanaActual,
        meta: 30,
      ),
      ActividadRegistro(
        id: 'act_11',
        emoji: '🗣️',
        titulo: 'REPASO SEMANAL DE FRASES',
        descripcion: 'Alcanza más reproducciones de oraciones en la semana',
        actual: r.oracionesSemanaActual,
        meta: 12,
      ),
      ActividadRegistro(
        id: 'act_12',
        emoji: '🧠',
        titulo: 'EXPLORACIÓN AMPLIA DE PALABRAS',
        descripcion: 'Aprende más palabras nuevas esta semana',
        actual: r.palabrasNuevasSemanaActual,
        meta: 15,
      ),
      ActividadRegistro(
        id: 'act_13',
        emoji: '🎯',
        titulo: 'PRÁCTICA INTENSA DE CLICS',
        descripcion: 'Suma mayor interacción con pictogramas en la semana',
        actual: r.clicsSemanaActual,
        meta: 35,
      ),
      ActividadRegistro(
        id: 'act_14',
        emoji: '📅',
        titulo: 'SEMANA CASI COMPLETA',
        descripcion: 'Mantén actividad casi todos los días de la semana',
        actual: diasSemana,
        meta: 6,
      ),
      ActividadRegistro(
        id: 'act_15',
        emoji: '🏆',
        titulo: 'TOTAL SEMANAL EN SECCIONES',
        descripcion: 'Suma números y palabras usados esta semana',
        actual: seleccionesSemana,
        meta: 25,
      ),
    ];
  }
}