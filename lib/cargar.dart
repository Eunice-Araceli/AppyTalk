import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'modelo.dart';

class PictogramaService {
  static final FlutterTts _flutterTts = FlutterTts();
  static Completer<void>? _speechCompleter;

  static bool _ttsEnlazado = false;
  static bool _handlersRegistrados = false;
  static Future<void>? _enlaceEnCurso;
  static String _idiomaEspanolActivo = 'es-MX';

  // Lista en memoria de pictogramas creados por el usuario
  static final List<Pictograma> _pictogramasPersonalizados = [];

  // Lista en memoria de categorías nuevas creadas por el usuario
  static final List<String> _categoriasPersonalizadas = [];

  // Categorías base protegidas que NO se pueden eliminar
  static const Set<String> _categoriasBaseProtegidas = {
    'SUJETOS',
    'VERBOS',
    'OBJETOS',
    'LUGARES',
    'EMOCIONES',
    'ADJETIVOS',
  };

  static final Map<String, List<String>> categoriasArchivos = {
    'SUJETOS': [
      'assets/json/sujetos.json',
      'assets/json/familia.json',
      'assets/json/profesiones.json',
    ],
    'VERBOS': [
      'assets/json/A.json',
      'assets/json/B.json',
      'assets/json/C.json',
      'assets/json/D.json',
      'assets/json/E.json',
      'assets/json/F.json',
      'assets/json/G.json',
      'assets/json/H.json',
      'assets/json/I.json',
      'assets/json/J.json',
      'assets/json/L.json',
      'assets/json/M.json',
      'assets/json/N.json',
      'assets/json/O.json',
      'assets/json/P.json',
      'assets/json/Q.json',
      'assets/json/R.json',
      'assets/json/S.json',
      'assets/json/T.json',
      'assets/json/U.json',
      'assets/json/V.json',
    ],
    'OBJETOS': [
      'assets/json/casa.json',
      'assets/json/dispositivos.json',
      'assets/json/utiles.json',
      'assets/json/comida.json',
      'assets/json/ropa.json',
      'assets/json/instrumentos.json',
      'assets/json/herramientas.json',
      'assets/json/juguetes.json',
      'assets/json/accesorios.json',
      'assets/json/transporte.json',
      'assets/json/animales.json',
      'assets/json/plantas.json',
      'assets/json/letras.json',
      'assets/json/numeros.json',
    ],
    'LUGARES': [
      'assets/json/lugares.json',
    ],
    'EMOCIONES': [
      'assets/json/emociones.json',
      'assets/json/estados.json',
    ],
    'ADJETIVOS': [
      'assets/json/adjetivos.json',
    ],
  };

  static final Set<String> categoriasConSubdivisionesInternas = {
    'CASA',
    'COMIDA',
    'LETRAS',
    'NUMEROS',
    'NÚMEROS',
    'ANIMALES',
    'PLANTAS',
  };

  static void _completarLocucionPendiente() {
    final completer = _speechCompleter;
    _speechCompleter = null;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }

  static void _marcarMotorEnlazado() {
    _ttsEnlazado = true;
  }

  static void _registrarHandlersUnaVez() {
    if (_handlersRegistrados) return;
    _handlersRegistrados = true;

    _flutterTts.setStartHandler(() {
      _marcarMotorEnlazado();
    });
    _flutterTts.setCompletionHandler(_completarLocucionPendiente);
    _flutterTts.setCancelHandler(_completarLocucionPendiente);
    _flutterTts.setErrorHandler((msg) {
      debugPrint('⚠️ Error en TTS: $msg');
      _completarLocucionPendiente();
    });
  }

  static Future<void> _esperarEnlaceNativoTts({
    Duration esperaMax = const Duration(seconds: 3),
  }) async {
    _registrarHandlersUnaVez();

    if (_ttsEnlazado) return;

    // Da margen inicial para que Android enlace el servicio TTS
    await Future.delayed(const Duration(milliseconds: 450));

    final inicio = DateTime.now();
    while (!_ttsEnlazado && DateTime.now().difference(inicio) < esperaMax) {
      try {
        final motores = await _flutterTts.getEngines;
        if (motores != null) {
          _ttsEnlazado = true;
          return;
        }
      } catch (_) {}
      await Future.delayed(const Duration(milliseconds: 250));
    }
  }

  static Future<bool> _configurarVozEspanolSegura() async {
    const candidatos = ['es-MX', 'es-ES', 'es-US', 'es-419', 'es'];
    bool idiomaAsignado = false;

    for (final codigo in candidatos) {
      try {
        final disponible = await _flutterTts.isLanguageAvailable(codigo);
        if (disponible == true) {
          await _flutterTts.setLanguage(codigo);
          _idiomaEspanolActivo = codigo;
          idiomaAsignado = true;
          break;
        }
      } catch (_) {}
    }

    if (!idiomaAsignado) {
      try {
        await _flutterTts.setLanguage(_idiomaEspanolActivo);
        idiomaAsignado = true;
      } catch (_) {}
    }

    // Evita llamar getVoices si no hay lista válida (previene NPE en Android)
    try {
      final voces = await _flutterTts.getVoices;
      if (voces is List && voces.isNotEmpty) {
        for (final voz in voces) {
          if (voz is Map) {
            final locale = (voz['locale'] ?? '').toString().toLowerCase();
            final name = (voz['name'] ?? '').toString().trim();
            if (locale.startsWith('es') && name.isNotEmpty) {
              await _flutterTts.setVoice({
                'name': name,
                'locale': voz['locale'].toString(),
              });
              idiomaAsignado = true;
              break;
            }
          }
        }
      }
    } catch (_) {}

    return idiomaAsignado;
  }

  static Future<void> _conectarMotorTts({int reintentos = 5}) async {
    if (_enlaceEnCurso != null) {
      await _enlaceEnCurso;
      return;
    }

    _enlaceEnCurso = _ejecutarConexionTts(reintentos: reintentos);
    try {
      await _enlaceEnCurso;
    } finally {
      _enlaceEnCurso = null;
    }
  }

  static Future<void> _ejecutarConexionTts({required int reintentos}) async {
    _registrarHandlersUnaVez();

    try {
      await _flutterTts.setSharedInstance(true);
    } catch (_) {}

    await _esperarEnlaceNativoTts();

    for (int intento = 0; intento < reintentos; intento++) {
      try {
        await _flutterTts.setSpeechRate(0.35);
        await _flutterTts.setVolume(1.0);
        await _flutterTts.setPitch(1.0);
        await _configurarVozEspanolSegura();
        _ttsEnlazado = true;
        return;
      } catch (e) {
        debugPrint(
          '⚠️ Esperando enlace TTS (${intento + 1}/$reintentos): $e',
        );
        await Future.delayed(const Duration(milliseconds: 300));
      }
    }

    _ttsEnlazado = true;
  }

  static Future<void> initTts() async {
    await _conectarMotorTts();

    // Cargar datos persistentes guardados por el usuario
    await cargarCategoriasPersonalizadasPersistentes();
    await cargarPictogramasPersonalizadosPersistentes();
  }

  // OBTENER LISTA DE PICTOGRAMAS PERSONALIZADOS
  static List<Pictograma> obtenerPictogramasPersonalizados() {
    return List.unmodifiable(_pictogramasPersonalizados);
  }

  // OBTENER LISTA DE CATEGORÍAS CREADAS POR EL USUARIO (EXCLUYE LAS BASE)
  static List<String> obtenerCategoriasPersonalizadas() {
    return List.unmodifiable(_categoriasPersonalizadas);
  }

  // MODIFICAR UN PICTOGRAMA PERSONALIZADO EXISTENTE
  static Future<void> actualizarPictogramaPersonalizado(
      Pictograma actualizado,
      ) async {
    final index =
    _pictogramasPersonalizados.indexWhere((p) => p.id == actualizado.id);
    if (index != -1) {
      _pictogramasPersonalizados[index] = actualizado;
      await guardarPictogramasPersonalizadosPersistentes();
    }
  }

  // ELIMINAR PICTOGRAMA PERSONALIZADO
  static Future<void> eliminarPictogramaPersonalizado(String id) async {
    _pictogramasPersonalizados.removeWhere((p) => p.id == id);
    await guardarPictogramasPersonalizadosPersistentes();
  }

  // ELIMINAR CATEGORÍA CREADA POR EL USUARIO (PROTEGE LAS BASE)
  static Future<void> eliminarCategoriaPersonalizada(String categoria) async {
    final catUpper = categoria.trim().toUpperCase();
    if (_categoriasBaseProtegidas.contains(catUpper)) return;

    _categoriasPersonalizadas.remove(catUpper);
    categoriasArchivos.remove(catUpper);

    // Eliminar también los pictogramas personalizados asociados a esa categoría eliminada
    _pictogramasPersonalizados.removeWhere(
          (p) => p.tipoPalabra.toUpperCase().trim() == catUpper,
    );

    await guardarCategoriasPersonalizadasPersistentes();
    await guardarPictogramasPersonalizadosPersistentes();
  }

  // PERSISTENCIA DE CATEGORÍAS NUEVAS CREADAS POR EL USUARIO
  static Future<void> agregarCategoriaNueva(String nuevaCategoria) async {
    final catUpper = nuevaCategoria.trim().toUpperCase();
    if (catUpper.isNotEmpty &&
        !categoriasArchivos.containsKey(catUpper) &&
        !_categoriasPersonalizadas.contains(catUpper)) {
      _categoriasPersonalizadas.add(catUpper);
      categoriasArchivos[catUpper] = [];
      await guardarCategoriasPersonalizadasPersistentes();
    }
  }

  static Future<void> cargarCategoriasPersonalizadasPersistentes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String>? guardadas = prefs.getStringList('categorias_custom');
      if (guardadas != null) {
        for (var cat in guardadas) {
          final catUpper = cat.toUpperCase();
          if (!_categoriasBaseProtegidas.contains(catUpper) &&
              !categoriasArchivos.containsKey(catUpper)) {
            categoriasArchivos[catUpper] = [];
            if (!_categoriasPersonalizadas.contains(catUpper)) {
              _categoriasPersonalizadas.add(catUpper);
            }
          }
        }
      }
    } catch (e) {
      debugPrint("⚠️ Error al cargar categorías personalizadas: $e");
    }
  }

  static Future<void> guardarCategoriasPersonalizadasPersistentes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('categorias_custom', _categoriasPersonalizadas);
    } catch (e) {
      debugPrint("⚠️ Error al guardar categorías personalizadas: $e");
    }
  }

  // PERSISTENCIA DE PICTOGRAMAS CREADOS POR EL USUARIO
  static Future<void> cargarPictogramasPersonalizadosPersistentes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String>? jsonList = prefs.getStringList('pictogramas_custom');
      if (jsonList != null) {
        _pictogramasPersonalizados.clear();
        for (var str in jsonList) {
          final Map<String, dynamic> map = json.decode(str);
          _pictogramasPersonalizados.add(
            Pictograma.fromJson(map, subcategoriaDefecto: 'GENERAL'),
          );
        }
      }
    } catch (e) {
      debugPrint("⚠️ Error al cargar pictogramas personalizados: $e");
    }
  }

  static Future<void> guardarPictogramasPersonalizadosPersistentes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> jsonList = _pictogramasPersonalizados
          .map((p) => json.encode(p.toJson()))
          .toList();
      await prefs.setStringList('pictogramas_custom', jsonList);
    } catch (e) {
      debugPrint("⚠️ Error al guardar pictogramas personalizados: $e");
    }
  }

  static Future<void> agregarPictogramaPersonalizado(
      String categoria,
      Pictograma p,
      ) async {
    _pictogramasPersonalizados.add(p);
    await guardarPictogramasPersonalizadosPersistentes();
  }

  static Future<void> reproducirTexto(String texto) async {
    final textoParaVoz = texto.trim().toLowerCase();
    if (textoParaVoz.isEmpty) return;

    if (!_ttsEnlazado) {
      await _conectarMotorTts(reintentos: 5);
    }

    try {
      await _flutterTts.stop();
    } catch (_) {}

    _completarLocucionPendiente();
    final completer = Completer<void>();
    _speechCompleter = completer;

    final duracionEstimada = Duration(
      seconds: (textoParaVoz.split(RegExp(r'\s+')).length * 2 + 4)
          .clamp(5, 25),
    );

    try {
      final resultado = await _flutterTts.speak(textoParaVoz);
      if (resultado == 0) {
        _ttsEnlazado = false;
        await _conectarMotorTts(reintentos: 4);
        await _flutterTts.speak(textoParaVoz);
      }
      await completer.future.timeout(
        duracionEstimada,
        onTimeout: () {
          _completarLocucionPendiente();
        },
      );
    } catch (e) {
      debugPrint('⚠️ Error al reproducir texto ("$textoParaVoz"): $e');
      _completarLocucionPendiente();
    }
  }

  static Future<void> detenerVoz() async {
    try {
      if (_ttsEnlazado) {
        await _flutterTts.stop();
      }
    } catch (e) {
      debugPrint('⚠️ Error al detener voz: $e');
    } finally {
      _completarLocucionPendiente();
    }
  }

  static Future<List<Pictograma>> cargarPorArchivoJson(
      String rutaArchivo,
      ) async {
    try {
      final jsonString = await rootBundle.loadString(rutaArchivo);
      final List<dynamic> jsonList = json.decode(jsonString);

      String nombreSubcategoriaDefecto = rutaArchivo
          .split('/')
          .last
          .replaceAll('.json', '')
          .replaceAll('_', ' ')
          .toUpperCase();

      List<Pictograma> lista = jsonList
          .map(
            (item) => Pictograma.fromJson(
          item,
          subcategoriaDefecto: nombreSubcategoriaDefecto,
        ),
      )
          .toList();

      // INCLUIR PICTOGRAMAS DEL USUARIO EN ESTA SUBCATEGORÍA
      final deUsuario = _pictogramasPersonalizados.where(
            (p) =>
        p.subcategoria.toUpperCase().trim() ==
            nombreSubcategoriaDefecto.toUpperCase().trim(),
      );
      lista.addAll(deUsuario);

      lista.sort((a, b) => a.etiqueta.compareTo(b.etiqueta));
      return lista;
    } catch (e) {
      debugPrint("⚠️ Error al cargar $rutaArchivo: $e");
      return [];
    }
  }

  static Future<List<Pictograma>> cargarPorCategoriaPrincipal(
      String categoria,
      ) async {
    final catUpper = categoria.toUpperCase().trim();
    final archivos =
        categoriasArchivos[catUpper] ?? categoriasArchivos[categoria];
    List<Pictograma> resultado = [];

    if (archivos != null && archivos.isNotEmpty) {
      for (String archivo in archivos) {
        final lista = await cargarPorArchivoJson(archivo);
        resultado.addAll(lista);
      }
    }

    // INCLUIR PICTOGRAMAS DEL USUARIO DE ESTA CATEGORÍA O SUBCATEGORÍA
    final deUsuario = _pictogramasPersonalizados.where(
          (p) =>
      p.tipoPalabra.toUpperCase().trim() == catUpper ||
          p.subcategoria.toUpperCase().trim() == catUpper,
    );

    for (var customItem in deUsuario) {
      if (!resultado.any((element) => element.id == customItem.id)) {
        resultado.add(customItem);
      }
    }

    resultado.sort((a, b) => a.etiqueta.compareTo(b.etiqueta));
    return resultado;
  }

  static Future<List<Pictograma>> cargarTodos() async {
    List<Pictograma> todos = [];
    for (String categoria in categoriasArchivos.keys) {
      final items = await cargarPorCategoriaPrincipal(categoria);
      todos.addAll(items);
    }

    todos.sort((a, b) => a.etiqueta.compareTo(b.etiqueta));
    return todos;
  }

  static Map<String, List<Pictograma>> obtenerSubdivisionesSiAplica(
      List<Pictograma> lista,
      String tituloBloque,
      ) {
    final tituloNorm = tituloBloque.toUpperCase().trim();

    if (!categoriasConSubdivisionesInternas.contains(tituloNorm)) {
      return {};
    }

    Map<String, List<Pictograma>> agrupados = {};
    for (var p in lista) {
      String sub = p.subcategoria.toUpperCase().trim();
      if (sub.isEmpty) sub = 'GENERAL';
      agrupados.putIfAbsent(sub, () => []).add(p);
    }

    if (agrupados.keys.length <= 1) {
      return {};
    }

    for (var key in agrupados.keys) {
      agrupados[key]!.sort((a, b) => a.etiqueta.compareTo(b.etiqueta));
    }

    return agrupados;
  }

  static String _detectarPersonaGramatical(List<Pictograma> contexto) {
    if (contexto.isEmpty) return 'yo';

    final sujetos = contexto.where(
          (p) =>
      p.tipoPalabra.toLowerCase().contains('sujeto') ||
          p.tipoPalabra.toLowerCase().contains('pronombre') ||
          p.subcategoria.contains('SUJETOS') ||
          p.subcategoria.contains('FAMILIA') ||
          p.subcategoria.contains('PROFESIONES'),
    );

    if (sujetos.isEmpty) return 'yo';

    final ultimoSujeto = sujetos.last;
    final etiqueta = ultimoSujeto.etiqueta.toLowerCase().trim();

    if (etiqueta == 'yo') return 'yo';
    if (etiqueta == 'tú' || etiqueta == 'tu') return 'tu';
    if (etiqueta == 'él' ||
        etiqueta == 'el' ||
        etiqueta == 'ella' ||
        etiqueta == 'usted') {
      return 'el_ella_usted';
    }
    if (etiqueta == 'nosotros' || etiqueta == 'nosotras') return 'nosotros';
    if (etiqueta == 'ellos' || etiqueta == 'ellas' || etiqueta == 'ustedes') {
      return 'ellos_ellas_ustedes';
    }

    return 'el_ella_usted';
  }

  static String obtenerVerboConjugado(
      Pictograma verbo,
      List<Pictograma> contexto, {
        String tiempo = 'presente',
      }) {
    if (verbo.jsonRaw == null || !verbo.jsonRaw!.containsKey('conjugaciones')) {
      return verbo.etiqueta;
    }

    try {
      final conjugaciones = verbo.jsonRaw!['conjugaciones'];
      final tiempoNorm = tiempo.toLowerCase().trim();
      final personaKey = _detectarPersonaGramatical(contexto);

      if (conjugaciones is Map<String, dynamic> &&
          conjugaciones.containsKey(tiempoNorm)) {
        final mapaTiempo = conjugaciones[tiempoNorm];
        if (mapaTiempo is Map<String, dynamic> &&
            mapaTiempo.containsKey(personaKey)) {
          final verboConjugado = mapaTiempo[personaKey]?.toString();
          if (verboConjugado != null && verboConjugado.isNotEmpty) {
            return verboConjugado;
          }
        }
      }
    } catch (e) {
      debugPrint(
        "⚠️ Error al obtener conjugación del verbo ${verbo.etiqueta}: $e",
      );
    }

    return verbo.etiqueta;
  }
}