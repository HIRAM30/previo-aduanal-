// ============================================================
// Integra Del Centro, S.C. - Sistema de Previos Aduanales
// Desarrollado por: Hiram Velazquez
// Versión: 2.3
// Cambios v2.3:
//   - Fix pantalla negra: Hive se inicializa dentro del SplashScreen
//     para no bloquear el arranque en teléfonos lentos
//   - Nueva opción: elegir foto de la galería además de cámara
//   - Diálogo de foto mejorado: primero tipo, luego fuente
// ============================================================

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'utils/image_helper.dart';

// ============================================================
// LICENCIA - Desarrollado por: Hiram Velazquez
// ============================================================
const String _fechaExpiracion = '2026-12-31';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final hoy = DateTime.now();
  final expira = DateTime.parse(_fechaExpiracion);

  if (hoy.isAfter(expira)) {
    runApp(const AppVencidaScreen());
    return;
  }

  // ── FIX PANTALLA NEGRA ──────────────────────────────────────
  // ANTES: Hive.initFlutter() bloqueaba el arranque.
  // AHORA: Solo corremos la app. Hive se abre en el SplashScreen
  //        mientras el logo ya es visible en pantalla.
  // ────────────────────────────────────────────────────────────
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Integra - Previos Aduanales',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: false,
        iconTheme: const IconThemeData(
          color: Colors.white,
          size: 24,
          opticalSize: 24,
        ),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF003087),
          foregroundColor: Colors.white,
          iconTheme: IconThemeData(color: Colors.white, size: 24),
        ),
      ),
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// ==================== SPLASH SCREEN ====================
// FIX: Hive se inicializa AQUÍ mientras el logo ya se ve.
// Es como mostrar el letrero de la tienda mientras acomodas
// el mostrador adentro — el cliente ya no espera en la calle.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    // Iniciar Hive en paralelo al mostrar el logo
    await Hive.initFlutter();
    await Hive.openBox('previos');

    // Mínimo 1.5s para que el splash se vea bien
    await Future.delayed(const Duration(milliseconds: 1500));

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/integra_logo.png',
              width: 200,
              height: 200,
              fit: BoxFit.contain,
              errorBuilder:
                  (context, error, stackTrace) => Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      color: const Color(0xFF003087),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.business,
                      size: 100,
                      color: Colors.white,
                    ),
                  ),
            ),
            const SizedBox(height: 30),
            const Text(
              'Integra Del Centro, S.C.',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF003087),
              ),
            ),
            const Text(
              'Sistema de Previos Aduanales',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 50),
            const CircularProgressIndicator(color: Color(0xFF003087)),
          ],
        ),
      ),
    );
  }
}

// ==================== PANTALLA PRINCIPAL ====================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Previos Aduanales')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: ElevatedButton(
              onPressed:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NuevoPrevioScreen(),
                    ),
                  ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
                minimumSize: const Size(double.infinity, 75),
                backgroundColor: const Color(0xFF003087),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_circle_outline, size: 28, color: Colors.white),
                  SizedBox(width: 10),
                  Text(
                    'Nuevo Previo',
                    style: TextStyle(fontSize: 20, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _searchController,
              textCapitalization: TextCapitalization.characters,
              onChanged:
                  (val) =>
                      setState(() => _searchQuery = val.trim().toUpperCase()),
              decoration: InputDecoration(
                hintText: 'Buscar por terminacion de House...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF003087)),
                suffixIcon:
                    _searchQuery.isNotEmpty
                        ? IconButton(
                          icon: const Icon(Icons.close, color: Colors.grey),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                        : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 12,
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: Hive.box('previos').listenable(),
              builder: (context, Box box, _) {
                if (box.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No hay previos guardados aun',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        Text(
                          'Presiona Nuevo Previo para comenzar',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                final keys = box.keys.toList().reversed.toList();
                final filtrados =
                    keys.where((key) {
                      if (_searchQuery.isEmpty) return true;
                      final data = box.get(key) as Map;
                      final house =
                          (data['house'] ?? '').toString().toUpperCase();
                      final referencia =
                          (data['referencia'] ?? '').toString().toUpperCase();
                      return house.contains(_searchQuery) ||
                          referencia.contains(_searchQuery);
                    }).toList();

                if (filtrados.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.search_off,
                          size: 56,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Sin resultados para "$_searchQuery"',
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  addAutomaticKeepAlives: false,
                  addRepaintBoundaries: false,
                  itemCount: filtrados.length,
                  itemBuilder: (context, index) {
                    final key = filtrados[index];
                    final data = box.get(key) as Map;
                    final fotos = List<String>.from(data['fotos'] ?? []);
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFF003087),
                          child: Icon(
                            Icons.description,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        title: Text(
                          data['referencia'] ?? 'Sin referencia',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          [
                            if ((data['cliente'] ?? '').isNotEmpty)
                              data['cliente'],
                            if ((data['almacen'] ?? '').isNotEmpty)
                              data['almacen'],
                            if ((data['house'] ?? '').isNotEmpty)
                              'House: ${data['house']}',
                            '${fotos.length} foto(s)',
                            data['fecha']?.substring(0, 10) ?? '',
                          ].join(' - '),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.picture_as_pdf,
                                color: Colors.red,
                                size: 28,
                              ),
                              tooltip: 'Generar PDF',
                              onPressed:
                                  () => _generateAndSharePDF(context, data),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.remove_red_eye,
                                color: Color(0xFF003087),
                                size: 28,
                              ),
                              tooltip: 'Ver detalle',
                              onPressed:
                                  () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) =>
                                              PrevioDetalleScreen(previo: data),
                                    ),
                                  ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generateAndSharePDF(BuildContext context, Map previo) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => const Center(
            child: CircularProgressIndicator(color: Color(0xFF003087)),
          ),
    );
    try {
      final pdf = pw.Document();
      final fotosPaths = List<String>.from(previo['fotos'] ?? []);
      final fotosTipos = List<String>.from(previo['fotosTipos'] ?? []);

      final documentos = <Map<String, String>>[];
      final averias = <Map<String, String>>[];
      final mercancias = <Map<String, String>>[];

      for (int i = 0; i < fotosPaths.length; i++) {
        if (!File(fotosPaths[i]).existsSync()) continue;
        final tipo = i < fotosTipos.length ? fotosTipos[i] : 'Mercancia';
        final entry = {'path': fotosPaths[i], 'tipo': tipo};
        if (tipo == 'Mercancia') {
          mercancias.add(entry);
        } else if (tipo == 'Averia') {
          averias.add(entry);
        } else {
          documentos.add(entry);
        }
      }

      final todasOrdenadas = [...documentos, ...averias, ...mercancias];

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build:
              (ctx) => pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Container(
                    padding: const pw.EdgeInsets.only(bottom: 12),
                    decoration: const pw.BoxDecoration(
                      border: pw.Border(
                        bottom: pw.BorderSide(
                          color: PdfColors.blue900,
                          width: 2,
                        ),
                      ),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'PREVIO ADUANAL',
                          style: pw.TextStyle(
                            fontSize: 22,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blue900,
                          ),
                        ),
                        pw.Text(
                          'Integra Del Centro, S.C.',
                          style: const pw.TextStyle(
                            fontSize: 11,
                            color: PdfColors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  pw.SizedBox(height: 20),
                  pw.Table(
                    border: pw.TableBorder.all(color: PdfColors.grey300),
                    children: [
                      _pdfRow(
                        'Referencia',
                        previo['referencia'] ?? '',
                        bold: true,
                      ),
                      if ((previo['cliente'] ?? '').isNotEmpty)
                        _pdfRow('Cliente', previo['cliente']),
                      if ((previo['almacen'] ?? '').isNotEmpty)
                        _pdfRow('Almacen', previo['almacen']),
                      if ((previo['house'] ?? '').isNotEmpty)
                        _pdfRow('Terminacion House', previo['house']),
                      _pdfRow('Fecha', previo['fecha']?.substring(0, 10) ?? ''),
                      if ((previo['observaciones'] ?? '').isNotEmpty)
                        _pdfRow('Observaciones', previo['observaciones']),
                    ],
                  ),
                  pw.SizedBox(height: 20),
                  pw.Text(
                    'Resumen:',
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue900,
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  if (documentos.isNotEmpty)
                    pw.Text(
                      '  Documentos: ${documentos.length}',
                      style: const pw.TextStyle(fontSize: 11),
                    ),
                  if (averias.isNotEmpty)
                    pw.Text(
                      '  Averias: ${averias.length}',
                      style: const pw.TextStyle(fontSize: 11),
                    ),
                  if (mercancias.isNotEmpty)
                    pw.Text(
                      '  Mercancia: ${mercancias.length}',
                      style: const pw.TextStyle(fontSize: 11),
                    ),
                ],
              ),
        ),
      );

      for (final foto in todasOrdenadas) {
        final imgBytes = File(foto['path']!).readAsBytesSync();
        final tipo = foto['tipo']!;
        final esAveria = tipo == 'Averia';
        final esMercancia = tipo == 'Mercancia';
        final color =
            esAveria
                ? PdfColors.red900
                : esMercancia
                ? PdfColors.blue900
                : PdfColors.orange800;

        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: pw.EdgeInsets.zero,
            build:
                (ctx) => pw.Stack(
                  children: [
                    pw.Positioned.fill(
                      child: pw.Image(
                        pw.MemoryImage(imgBytes),
                        fit: pw.BoxFit.cover,
                      ),
                    ),
                    pw.Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: pw.Container(
                        color: color,
                        padding: const pw.EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 16,
                        ),
                        child: pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              tipo.toUpperCase(),
                              style: pw.TextStyle(
                                color: PdfColors.white,
                                fontSize: 11,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.Text(
                              previo['referencia'] ?? '',
                              style: const pw.TextStyle(
                                color: PdfColors.white,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
          ),
        );
      }

      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/Previo_${previo['referencia']}.pdf');
      await file.writeAsBytes(await pdf.save());
      if (context.mounted) Navigator.pop(context);
      await Share.shareXFiles([
        XFile(file.path),
      ], text: 'Previo Aduanal - ${previo['referencia']}');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PDF generado y listo para compartir'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  pw.TableRow _pdfRow(String label, String value, {bool bold = false}) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(
            label,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}

// ==================== NUEVO PREVIO ====================
enum TipoFoto { mercancia, documento, averia }

// ── NUEVO en v2.3: de dónde viene la foto ──
enum FuenteFoto { camara, galeria }

class NuevoPrevioScreen extends StatefulWidget {
  const NuevoPrevioScreen({super.key});
  @override
  State<NuevoPrevioScreen> createState() => _NuevoPrevioScreenState();
}

class _NuevoPrevioScreenState extends State<NuevoPrevioScreen> {
  final _referenciaController = TextEditingController();
  final _clienteController = TextEditingController();
  final _almacenController = TextEditingController();
  final _houseController = TextEditingController();
  final _observacionesController = TextEditingController();
  final List<Map<String, dynamic>> _fotos = [];
  bool _isSaving = false;

  @override
  void dispose() {
    _referenciaController.dispose();
    _clienteController.dispose();
    _almacenController.dispose();
    _houseController.dispose();
    _observacionesController.dispose();
    super.dispose();
  }

  Color _colorTipo(String tipo) {
    if (tipo == 'Averia') return Colors.red.shade700;
    if (tipo == 'Mercancia') return const Color(0xFF003087);
    return Colors.orange.shade700;
  }

  // ── Paso 1: ¿Qué tipo de foto es? ──────────────────────────
  // ── Paso 2: ¿De dónde viene (cámara o galería)? ────────────
  Future<void> _agregarFoto() async {
    // Paso 1: tipo
    final TipoFoto? tipo = await showDialog<TipoFoto>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Tipo de Foto'),
            content: const Text('¿Qué vas a fotografiar?'),
            actions: [
              TextButton.icon(
                onPressed: () => Navigator.pop(context, TipoFoto.mercancia),
                icon: const Icon(Icons.inventory_2, color: Color(0xFF003087)),
                label: const Text('Mercancia'),
              ),
              TextButton.icon(
                onPressed: () => Navigator.pop(context, TipoFoto.documento),
                icon: const Icon(Icons.description, color: Colors.orange),
                label: const Text('Documento'),
              ),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context, TipoFoto.averia),
                icon: const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.white,
                ),
                label: const Text(
                  'Averia',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                ),
              ),
            ],
          ),
    );

    if (tipo == null || !mounted) return;

    // Paso 2: fuente
    final FuenteFoto? fuente = await showDialog<FuenteFoto>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('¿De dónde viene la foto?'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt,
                    color: Color(0xFF003087),
                    size: 32,
                  ),
                  title: const Text('Tomar foto ahora'),
                  subtitle: const Text('Usa la cámara del teléfono'),
                  onTap: () => Navigator.pop(context, FuenteFoto.camara),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library,
                    color: Colors.green,
                    size: 32,
                  ),
                  title: const Text('Elegir de galería'),
                  subtitle: const Text('Selecciona una foto ya tomada'),
                  onTap: () => Navigator.pop(context, FuenteFoto.galeria),
                ),
              ],
            ),
          ),
    );

    if (fuente == null || !mounted) return;

    await _capturarFoto(tipo, fuente);
  }

  Future<void> _capturarFoto(TipoFoto tipo, FuenteFoto fuente) async {
    try {
      final picker = ImagePicker();

      // Aquí es donde elegimos cámara o galería según el usuario
      final ImageSource source =
          fuente == FuenteFoto.camara
              ? ImageSource.camera
              : ImageSource.gallery;

      final XFile? pickedFile = await picker.pickImage(
        source: source,
        imageQuality: tipo == TipoFoto.documento ? 92 : 82,
        maxWidth: tipo == TipoFoto.documento ? 1800 : 1600,
        maxHeight: tipo == TipoFoto.documento ? 1800 : 1600,
      );
      if (pickedFile == null) return;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  tipo == TipoFoto.documento
                      ? 'Analizando documento...'
                      : 'Procesando foto...',
                ),
              ],
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }

      File original = File(pickedFile.path);
      File? processedFile;
      String tipoLabel;

      switch (tipo) {
        case TipoFoto.documento:
          processedFile = await ImageHelper.compressDocument(original);
          if (processedFile != null) {
            final detected = await ImageHelper.detectDocumentType(
              processedFile,
            );
            tipoLabel =
                (detected != null && detected.isNotEmpty)
                    ? detected
                    : 'Documento';
          } else {
            tipoLabel = 'Documento';
          }
          break;
        case TipoFoto.averia:
          processedFile = await ImageHelper.compressImage(original);
          tipoLabel = 'Averia';
          break;
        case TipoFoto.mercancia:
        default:
          processedFile = await ImageHelper.compressImage(original);
          tipoLabel = 'Mercancia';
          break;
      }

      if (processedFile != null && mounted) {
        setState(
          () => _fotos.add({
            'file': processedFile!,
            'tipo': tipoLabel,
            'tipoEnum': tipo,
          }),
        );
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Foto guardada: $tipoLabel'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  void _removePhoto(int index) => setState(() => _fotos.removeAt(index));

  Future<void> _savePrevio() async {
    final referencia = _referenciaController.text.trim();
    final cliente = _clienteController.text.trim();
    if (referencia.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Ingresa la referencia')));
      return;
    }
    if (cliente.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa el nombre del cliente')),
      );
      return;
    }
    if (_fotos.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Agrega al menos una foto')));
      return;
    }
    setState(() => _isSaving = true);
    final box = Hive.box('previos');
    final data = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'referencia': referencia,
      'cliente': cliente,
      'almacen': _almacenController.text.trim(),
      'house': _houseController.text.trim(),
      'fecha': DateTime.now().toIso8601String(),
      'observaciones': _observacionesController.text.trim(),
      'fotos': _fotos.map((f) => (f['file'] as File).path).toList(),
      'fotosTipos': _fotos.map((f) => f['tipo'] as String).toList(),
    };
    await box.put(data['id'], data);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Previo guardado correctamente'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final docCount =
        _fotos
            .where((f) => f['tipo'] != 'Mercancia' && f['tipo'] != 'Averia')
            .length;
    final averiaCount = _fotos.where((f) => f['tipo'] == 'Averia').length;
    final mercCount = _fotos.where((f) => f['tipo'] == 'Mercancia').length;

    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo Previo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _referenciaController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Referencia / Pedimento / Contenedor *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.tag),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _clienteController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Cliente *',
                hintText: 'Nombre del dueno de la carga',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.business),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _almacenController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Almacen',
                hintText: 'Nombre o numero del almacen',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.warehouse),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _houseController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Terminacion House',
                hintText: 'Ultimos digitos del numero de carga',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.numbers),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _observacionesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Observaciones',
                hintText: 'Notas adicionales...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.notes),
              ),
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 12),

            // ── Botón ahora abre los dos pasos (tipo + fuente) ──
            ElevatedButton(
              onPressed: _agregarFoto,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF003087),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo, size: 26, color: Colors.white),
                  SizedBox(width: 10),
                  Text(
                    'Agregar Foto',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),
            Text(
              'Fotos: ${_fotos.length}  |  Doc: $docCount  Averia: $averiaCount  Merc: $mercCount',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            if (_fotos.isNotEmpty) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 145,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _fotos.length,
                  itemBuilder: (context, index) {
                    final foto = _fotos[index];
                    final tipo = foto['tipo'] as String;
                    final color = _colorTipo(tipo);
                    return Stack(
                      children: [
                        Container(
                          margin: const EdgeInsets.only(right: 10, top: 8),
                          width: 115,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: color, width: 2),
                          ),
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                                child: Image.file(
                                  foto['file'] as File,
                                  height: 105,
                                  width: 115,
                                  fit: BoxFit.cover,
                                  cacheHeight: 200,
                                  cacheWidth: 200,
                                ),
                              ),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.15),
                                  borderRadius: const BorderRadius.vertical(
                                    bottom: Radius.circular(6),
                                  ),
                                ),
                                child: Text(
                                  tipo,
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: color,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          top: 0,
                          right: 2,
                          child: GestureDetector(
                            onTap: () => _removePhoto(index),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _isSaving ? null : _savePrevio,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.save_alt, color: Colors.white, size: 24),
                  const SizedBox(width: 10),
                  Text(
                    _isSaving ? 'Guardando...' : 'Guardar Previo',
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ==================== DETALLE DE PREVIO ====================
class PrevioDetalleScreen extends StatelessWidget {
  final Map previo;
  const PrevioDetalleScreen({super.key, required this.previo});

  Color _colorTipo(String tipo) {
    if (tipo == 'Averia') return Colors.red.shade700;
    if (tipo == 'Mercancia') return const Color(0xFF003087);
    return Colors.orange.shade700;
  }

  @override
  Widget build(BuildContext context) {
    final fotos = List<String>.from(previo['fotos'] ?? []);
    final fotosTipos = List<String>.from(
      previo['fotosTipos'] ?? List.filled(fotos.length, 'Foto'),
    );

    final indexados = List.generate(
      fotos.length,
      (i) => {'path': fotos[i], 'tipo': fotosTipos[i]},
    );
    final documentos =
        indexados
            .where((f) => f['tipo'] != 'Mercancia' && f['tipo'] != 'Averia')
            .toList();
    final averias = indexados.where((f) => f['tipo'] == 'Averia').toList();
    final mercancias =
        indexados.where((f) => f['tipo'] == 'Mercancia').toList();
    final ordenadas = [...documentos, ...averias, ...mercancias];

    return Scaffold(
      appBar: AppBar(title: Text(previo['referencia'] ?? 'Detalle del Previo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _infoRow(Icons.tag, 'Referencia', previo['referencia']),
          _infoRow(Icons.business, 'Cliente', previo['cliente']),
          _infoRow(Icons.warehouse, 'Almacen', previo['almacen']),
          _infoRow(Icons.numbers, 'Terminacion House', previo['house']),
          _infoRow(
            Icons.calendar_today,
            'Fecha',
            previo['fecha']?.substring(0, 10),
          ),
          if ((previo['observaciones'] ?? '').isNotEmpty)
            _infoRow(Icons.notes, 'Observaciones', previo['observaciones']),
          const SizedBox(height: 20),
          Text(
            'Fotografias (${fotos.length})',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.82,
            ),
            itemCount: ordenadas.length,
            itemBuilder: (context, index) {
              final f = ordenadas[index];
              final path = f['path'] as String;
              final tipo = f['tipo'] as String;
              final color = _colorTipo(tipo);
              if (!File(path).existsSync()) {
                return const Center(
                  child: Icon(Icons.broken_image, color: Colors.grey, size: 40),
                );
              }
              return Column(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(8),
                      ),
                      child: Image.file(
                        File(path),
                        fit: BoxFit.cover,
                        width: double.infinity,
                        cacheHeight: 300,
                        cacheWidth: 300,
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      border: Border(top: BorderSide(color: color, width: 2)),
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(8),
                      ),
                    ),
                    child: Text(
                      tipo,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF003087)),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 15, color: Colors.black87),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== PANTALLA LICENCIA VENCIDA ====================
class AppVencidaScreen extends StatelessWidget {
  const AppVencidaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF003087),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock, size: 90, color: Colors.white),
                const SizedBox(height: 30),
                const Text(
                  'Licencia Vencida',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'El periodo de uso de esta aplicacion ha concluido.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Contacta a tu proveedor para renovar.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: Colors.white60),
                ),
                const SizedBox(height: 50),
                ElevatedButton.icon(
                  onPressed: () => exit(0),
                  icon: const Icon(Icons.close, color: Color(0xFF003087)),
                  label: const Text(
                    'Cerrar',
                    style: TextStyle(
                      fontSize: 18,
                      color: Color(0xFF003087),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 40,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
