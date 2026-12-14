import 'dart:async';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ResultadoPrediccionLlm {
  final String textoBase;
  final String sugerencia;

  const ResultadoPrediccionLlm({
    this.textoBase = '',
    this.sugerencia = '',
  });

  bool get tieneSugerencia => sugerencia.trim().isNotEmpty;

  String get textoFinal {
    if (!tieneSugerencia) return textoBase;
    final base = textoBase.trimRight();
    final sug = sugerencia.trimLeft();
    return base.isEmpty ? sug : '$base $sug';
  }
}

class MiniLlmOfflineService {
  Timer? _debounceTimer;
  int _requestId = 0;

  late final GenerativeModel _model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-2.5-flash-lite',
    generationConfig: GenerationConfig(
      temperature: 0.3,
      maxOutputTokens: 40,
    ),
    systemInstruction: Content.system(
      'Eres el motor de autocompletado predictivo de AppyTalk (app de comunicación '
          'aumentativa en español). Dada una frase parcial en mayúsculas o minúsculas, '
          'devuelve ÚNICAMENTE las siguientes 1 a 4 palabras en MAYÚSCULAS para completar '
          'la oración de forma natural y educada. No repitas lo que el usuario ya escribió, '
          'no agregues comillas ni explicaciones.',
    ),
  );

  Future<void> verificarEInicializar() async {
    // Firebase AI Logic no requiere descarga ni carga de archivos locales.
  }

  void programarPrediccion({
    required String textoActual,
    required List<String> frasesFavoritas,
    required ValueChanged<bool> onLoadingChanged,
    required ValueChanged<ResultadoPrediccionLlm> onPrediccionLista,
  }) {
    _debounceTimer?.cancel();
    final limpio = textoActual.trim();

    if (limpio.length < 2) {
      onLoadingChanged(false);
      onPrediccionLista(const ResultadoPrediccionLlm());
      return;
    }

    // 1. Coincidencia instantánea con frases favoritas guardadas
    for (final fav in frasesFavoritas) {
      if (fav.toUpperCase().startsWith(limpio.toUpperCase()) &&
          fav.length > limpio.length) {
        final resto = fav.substring(limpio.length).trim();
        if (resto.isNotEmpty) {
          onLoadingChanged(false);
          onPrediccionLista(
            ResultadoPrediccionLlm(textoBase: textoActual, sugerencia: resto),
          );
          return;
        }
      }
    }

    // 2. Predicción en la nube con Gemini (espera 650ms tras dejar de escribir/tocar)
    final currentReq = ++_requestId;
    _debounceTimer = Timer(const Duration(milliseconds: 650), () async {
      onLoadingChanged(true);
      try {
        final prompt = 'Completa esta frase de comunicación: "$limpio"';
        final response = await _model.generateContent([Content.text(prompt)]);
        if (currentReq != _requestId) return;

        var sugerencia = (response.text ?? '').trim().toUpperCase();
        // Evitar que repita el texto base si el modelo lo incluyó
        if (sugerencia.startsWith(limpio.toUpperCase())) {
          sugerencia = sugerencia.substring(limpio.length).trim();
        }

        onLoadingChanged(false);
        onPrediccionLista(
          ResultadoPrediccionLlm(textoBase: textoActual, sugerencia: sugerencia),
        );
      } catch (e) {
        if (currentReq != _requestId) return;
        debugPrint('Error en predicción Firebase AI: $e');
        onLoadingChanged(false);
        onPrediccionLista(const ResultadoPrediccionLlm());
      }
    });
  }

  void dispose() {
    _debounceTimer?.cancel();
  }
}

class MiniLlmCampoFrase extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final FocusNode keyboardFocusNode;
  final ScrollController scrollController;
  final MiniLlmOfflineService llmService;
  final ResultadoPrediccionLlm prediccion;
  final bool generando;
  final VoidCallback onAceptarPrediccion;
  final VoidCallback onBorrarPalabra;

  const MiniLlmCampoFrase({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.keyboardFocusNode,
    required this.scrollController,
    required this.llmService,
    required this.prediccion,
    required this.generando,
    required this.onAceptarPrediccion,
    required this.onBorrarPalabra,
  });

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: keyboardFocusNode,
      onKeyEvent: (event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.tab &&
            prediccion.tieneSugerencia) {
          onAceptarPrediccion();
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            focusNode: focusNode,
            scrollController: scrollController,
            maxLines: 2,
            minLines: 1,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Colors.black87,
            ),
            decoration: const InputDecoration(
              hintText: 'Toca pictogramas o escribe aquí...',
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 4),
            ),
          ),
          if (generando)
            const Padding(
              padding: EdgeInsets.only(bottom: 2),
              child: Text(
                'Pensando sugerencia...',
                style: TextStyle(fontSize: 11, color: Colors.black45, fontStyle: FontStyle.italic),
              ),
            )
          else if (prediccion.tieneSugerencia)
            GestureDetector(
              onTap: onAceptarPrediccion,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF5A97B8).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '+ ${prediccion.sugerencia}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5A97B8),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}