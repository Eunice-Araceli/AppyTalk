import 'dart:math';
import 'package:flutter/material.dart';
import 'registro.dart';

class DashboardScreen extends StatefulWidget {
  final int initialTab; // 0: Dashboard, 1: Actividades

  const DashboardScreen({super.key, this.initialTab = 0});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with WidgetsBindingObserver {
  late int _tabIndex;

  // Paleta de azules unificada
  static const _colorFondo = Color(0xFFD9EDFF);
  static const _colorCard = Color(0xFFA9D4F2);
  static const _colorCardInterna = Color(0xFFE9F6FF);
  static const _colorBorde = Color(0xFF5596CB);
  static const _colorTexto = Color(0xFF153C5B);
  static const _colorSecundario = Color(0xFF315B79);
  static const _colorAcento = Color(0xFF397DA9);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tabIndex = widget.initialTab == 1 ? 1 : 0;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final mesActual = TelemetriaService.claveMesActual();
    final resumen = TelemetriaService.obtenerResumenMes(mesActual);
    final actividades = TelemetriaService.obtenerActividadesSemanales(mesActual);
    final tituloPantalla = _tabIndex == 0 ? 'DASHBOARD' : 'ACTIVIDADES';

    return Scaffold(
      backgroundColor: _colorFondo,
      body: SafeArea(
        child: Column(
          children: [
            _buildBarraSuperiorRegreso(context, tituloPantalla),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: _tabIndex == 0
                    ? _buildVistaDashboard(resumen, actividades)
                    : _buildVistaActividades(resumen, actividades),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarraSuperiorRegreso(BuildContext context, String titulo) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: const BoxDecoration(
        color: _colorCard,
        border: Border(
          bottom: BorderSide(color: _colorBorde, width: 1.4),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: _colorTexto),
            tooltip: 'Regresar al principal',
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              titulo,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: _colorTexto,
                letterSpacing: 0.4,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: _colorTexto),
            tooltip: 'Actualizar datos',
            onPressed: () => setState(() {}),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _colorCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _colorBorde, width: 1.4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A2D6996),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildTituloSeccion(String titulo) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 8),
      child: Text(
        titulo.toUpperCase(),
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: _colorTexto,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  // =========================================================================
  // VISTA 0: DASHBOARD
  // =========================================================================
  Widget _buildVistaDashboard(
      ResumenTelemetriaMes resumen,
      List<ActividadRegistro> actividades,
      ) {
    final top4Socio =
    TelemetriaService.obtenerTop4Socioemocionales(resumen.claveMes);
    final radarMap =
    TelemetriaService.obtenerRadarSocioemocional(resumen.claveMes);

    final radarEntries = radarMap.entries.take(4).toList();
    while (radarEntries.length < 4) {
      radarEntries.add(const MapEntry('SIN DATOS', 0.0));
    }

    final valoresRadar =
    radarEntries.map((e) => e.value.clamp(0.0, 1.0)).toList();
    final etiquetasRadar = radarEntries.map((e) => e.key).toList();

    final top5Oraciones =
    TelemetriaService.obtenerTop5Oraciones(resumen.claveMes);
    final top4Categorias =
    TelemetriaService.obtenerTop4Categorias(resumen.claveMes);

    final completadasCount = actividades.where((a) => a.completada).length;
    final promedioActividades = actividades.isEmpty
        ? 0.0
        : actividades.fold<double>(0.0, (acc, a) => acc + a.progreso) /
        actividades.length;

    const coloresTop4 = [
      Color(0xFF397DA9),
      Color(0xFF5596CB),
      Color(0xFF285D83),
      Color(0xFF72B5E3),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTituloSeccion('Resumen de sesión reciente'),
        _buildCard(
          child: Column(
            children: [
              _buildFilaResumen('🕒', resumen.ultimaVezTexto),
              const SizedBox(height: 8),
              _buildFilaResumen(
                '${resumen.palabrasNuevas}',
                '${resumen.palabrasNuevas} Palabras Nuevas Aprendidas',
              ),
              const SizedBox(height: 8),
              _buildFilaResumen('💬', '${resumen.oracionesCount} Oraciones'),
              const SizedBox(height: 8),
              _buildFilaResumen(
                '🎯',
                '$completadasCount de ${actividades.length} Actividades Completadas',
              ),
            ],
          ),
        ),
        _buildCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'MÁS USADO — TOP 4',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _colorTexto,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _colorCardInterna,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _colorBorde, width: 1.2),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 125,
                      height: 125,
                      child: CustomPaint(
                        painter: _CirculoTop4Painter(
                          items: top4Categorias,
                          colores: coloresTop4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(top4Categorias.length, (i) {
                          final item = top4Categorias[i];
                          final color = coloresTop4[i % coloresTop4.length];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${i + 1}. ${item.key}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: _colorTexto,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${item.value}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: _colorSecundario,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _buildCard(
          child: Row(
            children: [
              Expanded(
                flex: 46,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'RADAR SOCIOEMOCIONAL (TOP 4)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _colorTexto,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (int i = 0; i < top4Socio.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          '${i + 1}. ${top4Socio[i].key} (${top4Socio[i].value})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _colorSecundario,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 54,
                child: Container(
                  height: 155,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _colorCardInterna,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: _colorBorde, width: 1.2),
                  ),
                  child: CustomPaint(
                    painter: _RadarPainter(
                      valores: valoresRadar,
                      etiquetas: etiquetasRadar,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        _buildCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PALABRAS APRENDIDAS POR SECCIÓN',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _colorTexto,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                height: 145,
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _colorCardInterna,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _colorBorde, width: 1.2),
                ),
                child: CustomPaint(
                  painter: _BarrasSeccionPainter(
                    numeros: resumen.numerosCount,
                    palabras: resumen.palabrasSeccionCount,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildLeyendaItem(
                    'Números:',
                    '${resumen.numerosCount} palabras',
                  ),
                  _buildLeyendaItem(
                    'Palabras:',
                    '${resumen.palabrasSeccionCount} palabras',
                  ),
                ],
              ),
            ],
          ),
        ),
        _buildCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PROGRESO SEMANAL DE ACTIVIDADES',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _colorTexto,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                height: 145,
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _colorCardInterna,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _colorBorde, width: 1.2),
                ),
                child: CustomPaint(
                  painter: _BarrasProgresoSemanalPainter(
                    palabrasSem: resumen.palabrasNuevasSemanaActual,
                    oracionesSem: resumen.oracionesSemanaActual,
                    clicsSem: resumen.clicsSemanaActual,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildLeyendaItem(
                    'Completadas:',
                    '$completadasCount/${actividades.length}',
                  ),
                  _buildLeyendaItem(
                    'Avance:',
                    '${(promedioActividades * 100).round()}%',
                  ),
                ],
              ),
            ],
          ),
        ),
        _buildCard(
          child: Row(
            children: [
              const Expanded(
                flex: 48,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CONSTANCIA Y TIEMPO DE USO',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _colorTexto,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Seguimiento de minutos activos y días de práctica.',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _colorSecundario,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 52,
                child: Container(
                  height: 145,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _colorCardInterna,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: _colorBorde, width: 1.2),
                  ),
                  child: CustomPaint(
                    painter: _AnilloTiempoUsoPainter(
                      minutosSemana: resumen.minutosSemanaActual,
                      minutosMes: resumen.minutosTotalesMes,
                      rachaDias: resumen.rachaDias,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        _buildCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'TOP 5 ORACIONES MÁS USADAS',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _colorTexto,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _colorCardInterna,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _colorBorde, width: 1.2),
                ),
                child: top5Oraciones.isEmpty
                    ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Aún no hay oraciones registradas en este mes.',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _colorSecundario,
                    ),
                  ),
                )
                    : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < top5Oraciones.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${i + 1}. ${top5Oraciones[i].key}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: _colorTexto,
                                ),
                              ),
                            ),
                            Text(
                              '${top5Oraciones[i].value} veces',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: _colorAcento,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // VISTA 1: ACTIVIDADES SEMANALES (15 actividades, reinicio semanal)
  // =========================================================================
  Widget _buildVistaActividades(
      ResumenTelemetriaMes resumen,
      List<ActividadRegistro> actividades,
      ) {
    final completadasCount = actividades.where((a) => a.completada).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTituloSeccion('Semana activa: ${resumen.claveSemana}'),
        _buildCard(
          child: Column(
            children: [
              _buildDatoFila(
                '🔄 Reinicio semanal:',
                'Semana ${resumen.claveSemana}',
              ),
              const SizedBox(height: 8),
              _buildDatoFila(
                '⏱️ Tiempo esta semana:',
                '${resumen.minutosSemanaActual} min',
              ),
              const SizedBox(height: 8),
              _buildDatoFila(
                '🎯 Completadas esta semana:',
                '$completadasCount de ${actividades.length}',
              ),
            ],
          ),
        ),
        _buildCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'LISTA DE ACTIVIDADES',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _colorTexto,
                ),
              ),
              const SizedBox(height: 10),
              for (final act in actividades)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: _colorCardInterna,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _colorBorde, width: 1.2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(act.emoji, style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              act.titulo,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: _colorTexto,
                              ),
                            ),
                          ),
                          Text(
                            '${act.porcentaje}% (${act.actual}/${act.meta})',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _colorAcento,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        act.descripcion,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _colorSecundario,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: act.progreso,
                          minHeight: 8,
                          backgroundColor: const Color(0xFFD9EDFF),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            act.completada
                                ? const Color(0xFF285D83)
                                : _colorAcento,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilaResumen(String badge, String texto) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _colorCardInterna,
            shape: BoxShape.circle,
            border: Border.all(color: _colorBorde, width: 1.2),
          ),
          child: Text(
            badge,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: _colorAcento,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            texto,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: _colorTexto,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLeyendaItem(String etiqueta, String valor) {
    return Column(
      children: [
        Text(
          etiqueta,
          style: const TextStyle(fontSize: 12, color: _colorSecundario),
        ),
        const SizedBox(height: 2),
        Text(
          valor,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: _colorTexto,
          ),
        ),
      ],
    );
  }

  Widget _buildDatoFila(String etiqueta, String valor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          etiqueta,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: _colorSecundario,
          ),
        ),
        Text(
          valor,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: _colorTexto,
          ),
        ),
      ],
    );
  }
}

class _CirculoTop4Painter extends CustomPainter {
  final List<MapEntry<String, int>> items;
  final List<Color> colores;

  const _CirculoTop4Painter({required this.items, required this.colores});

  @override
  void paint(Canvas canvas, Size size) {
    if (items.isEmpty) return;

    final total = items.fold<int>(0, (acc, e) => acc + max(0, e.value));
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 4;
    final rect = Rect.fromCircle(center: center, radius: radius);

    if (total == 0) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = const Color(0xFFA9D4F2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10,
      );
      return;
    }

    double startAngle = -pi / 2;
    for (int i = 0; i < items.length; i++) {
      final val = max(0, items[i].value);
      final sweep = (val / total) * 2 * pi;
      final paint = Paint()
        ..color = colores[i % colores.length]
        ..style = PaintingStyle.fill;

      canvas.drawArc(rect, startAngle, sweep, true, paint);
      startAngle += sweep;
    }

    canvas.drawCircle(
      center,
      radius * 0.42,
      Paint()..color = const Color(0xFFE9F6FF),
    );
  }

  @override
  bool shouldRepaint(covariant _CirculoTop4Painter oldDelegate) {
    return oldDelegate.items != items;
  }
}

class _RadarPainter extends CustomPainter {
  final List<double> valores;
  final List<String> etiquetas;

  const _RadarPainter({required this.valores, required this.etiquetas});

  @override
  void paint(Canvas canvas, Size size) {
    final n = etiquetas.length;
    if (n == 0 || valores.length != n) return;

    final cx = size.width / 2;
    final cy = size.height / 2 + 2;
    final radio = max(12.0, min(size.width, size.height) / 2 - 22);

    final rejillaPaint = Paint()
      ..color = const Color(0xFFA9D4F2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int nivel = 1; nivel <= 4; nivel++) {
      final r = radio * (nivel / 4);
      final path = Path();
      for (int i = 0; i < n; i++) {
        final ang = -pi / 2 + (2 * pi * i) / n;
        final x = cx + cos(ang) * r;
        final y = cy + sin(ang) * r;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, rejillaPaint);
    }

    final datosPath = Path();
    for (int i = 0; i < n; i++) {
      final ang = -pi / 2 + (2 * pi * i) / n;
      final r = radio * valores[i].clamp(0.0, 1.0);
      final x = cx + cos(ang) * r;
      final y = cy + sin(ang) * r;
      if (i == 0) {
        datosPath.moveTo(x, y);
      } else {
        datosPath.lineTo(x, y);
      }

      final tp = TextPainter(
        text: TextSpan(
          text: etiquetas[i],
          style: const TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF153C5B),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final lx = cx + cos(ang) * (radio + 11) - tp.width / 2;
      final ly = cy + sin(ang) * (radio + 11) - tp.height / 2;
      tp.paint(canvas, Offset(lx, ly));
    }
    datosPath.close();

    canvas.drawPath(
      datosPath,
      Paint()
        ..color = const Color(0x59397DA9)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      datosPath,
      Paint()
        ..color = const Color(0xFF397DA9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) {
    return oldDelegate.valores != valores || oldDelegate.etiquetas != etiquetas;
  }
}

class _BarrasSeccionPainter extends CustomPainter {
  final int numeros;
  final int palabras;

  const _BarrasSeccionPainter({required this.numeros, required this.palabras});

  @override
  void paint(Canvas canvas, Size size) {
    final maxVal = max(1, max(numeros, palabras));
    final baseY = size.height - 20;
    final altoMax = max(10.0, size.height - 38);

    final barras = [
      ('Números', numeros, const Color(0xFF397DA9), size.width * 0.28),
      ('Palabras', palabras, const Color(0xFF285D83), size.width * 0.72),
    ];

    for (final b in barras) {
      final alto = altoMax * (b.$2 / maxVal);
      const ancho = 36.0;
      final left = b.$4 - ancho / 2;
      final top = baseY - alto;

      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(left, top, ancho, alto),
          topLeft: const Radius.circular(8),
          topRight: const Radius.circular(8),
        ),
        Paint()..color = b.$3,
      );

      final valTp = TextPainter(
        text: TextSpan(
          text: '${b.$2}',
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Color(0xFF153C5B),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      valTp.paint(canvas, Offset(b.$4 - valTp.width / 2, top - 14));

      final lblTp = TextPainter(
        text: TextSpan(
          text: b.$1,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Color(0xFF153C5B),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      lblTp.paint(canvas, Offset(b.$4 - lblTp.width / 2, baseY + 4));
    }
  }

  @override
  bool shouldRepaint(covariant _BarrasSeccionPainter oldDelegate) {
    return oldDelegate.numeros != numeros || oldDelegate.palabras != palabras;
  }
}

class _BarrasProgresoSemanalPainter extends CustomPainter {
  final int palabrasSem;
  final int oracionesSem;
  final int clicsSem;

  const _BarrasProgresoSemanalPainter({
    required this.palabrasSem,
    required this.oracionesSem,
    required this.clicsSem,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final maxVal = max(1, max(palabrasSem, max(oracionesSem, clicsSem)));
    final baseY = size.height - 20;
    final altoMax = max(10.0, size.height - 38);

    final barras = [
      ('Palabras', palabrasSem, const Color(0xFF397DA9), size.width * 0.20),
      ('Oraciones', oracionesSem, const Color(0xFF5596CB), size.width * 0.50),
      ('Clics', clicsSem, const Color(0xFF285D83), size.width * 0.80),
    ];

    for (final b in barras) {
      final alto = altoMax * (b.$2 / maxVal);
      const ancho = 32.0;
      final left = b.$4 - ancho / 2;
      final top = baseY - alto;

      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(left, top, ancho, alto),
          topLeft: const Radius.circular(8),
          topRight: const Radius.circular(8),
        ),
        Paint()..color = b.$3,
      );

      final valTp = TextPainter(
        text: TextSpan(
          text: '${b.$2}',
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Color(0xFF153C5B),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      valTp.paint(canvas, Offset(b.$4 - valTp.width / 2, top - 14));

      final lblTp = TextPainter(
        text: TextSpan(
          text: b.$1,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF153C5B),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      lblTp.paint(canvas, Offset(b.$4 - lblTp.width / 2, baseY + 4));
    }
  }

  @override
  bool shouldRepaint(covariant _BarrasProgresoSemanalPainter oldDelegate) {
    return oldDelegate.palabrasSem != palabrasSem ||
        oldDelegate.oracionesSem != oracionesSem ||
        oldDelegate.clicsSem != clicsSem;
  }
}

class _AnilloTiempoUsoPainter extends CustomPainter {
  final int minutosSemana;
  final int minutosMes;
  final int rachaDias;

  const _AnilloTiempoUsoPainter({
    required this.minutosSemana,
    required this.minutosMes,
    required this.rachaDias,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 8;
    const strokeWidth = 10.0;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFFA9D4F2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    final progreso = (minutosSemana / 30).clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progreso,
      false,
      Paint()
        ..color = const Color(0xFF397DA9)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = strokeWidth,
    );

    final minTp = TextPainter(
      text: TextSpan(
        text: '$minutosSemana min',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Color(0xFF153C5B),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final subTp = TextPainter(
      text: TextSpan(
        text: 'Mes: ${minutosMes}m · ${rachaDias}d',
        style: const TextStyle(
          fontSize: 8.5,
          fontWeight: FontWeight.bold,
          color: Color(0xFF315B79),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    minTp.paint(
      canvas,
      Offset(center.dx - minTp.width / 2, center.dy - minTp.height + 1),
    );
    subTp.paint(
      canvas,
      Offset(center.dx - subTp.width / 2, center.dy + 2),
    );
  }

  @override
  bool shouldRepaint(covariant _AnilloTiempoUsoPainter oldDelegate) {
    return oldDelegate.minutosSemana != minutosSemana ||
        oldDelegate.minutosMes != minutosMes ||
        oldDelegate.rachaDias != rachaDias;
  }
}