import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/pigeon.dart';
import '../services/database_service.dart';
import '../theme/app_colors.dart';
import '../utils/image_provider_helper.dart';

class PedigreeScreen extends StatefulWidget {
  const PedigreeScreen({
    super.key,
    required this.pigeonId,
  });

  final String pigeonId;

  @override
  State<PedigreeScreen> createState() => _PedigreeScreenState();
}

class _PedigreeScreenState extends State<PedigreeScreen>
    with SingleTickerProviderStateMixin {
  static const int _maxGenerations = 4;

  late final TabController _tabController;
  final GlobalKey<_AncestorsViewState> _ancestorsKey =
      GlobalKey<_AncestorsViewState>();

  bool _loading = true;
  late List<Pigeon> _all;
  late Map<String, Pigeon> _byId;
  Pigeon? _root;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
    });

    try {
      final all = await DatabaseService.getAllPigeons();
      final byId = <String, Pigeon>{for (final p in all) p.id: p};
      final root = byId[widget.pigeonId];

      if (!mounted) return;
      setState(() {
        _all = all;
        _byId = byId;
        _root = root;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _root == null
        ? 'Pedigree'
        : '${_root!.name ?? _root!.ringNumber}';

    return Scaffold(
      appBar: AppBar(
        title: Text('Pedigree • $title'),
        actions: [
          IconButton(
            tooltip: 'Exporter PDF',
            onPressed: _root == null
                ? null
                : () async {
                    final state = _ancestorsKey.currentState;
                    if (state == null) return;
                    await state.exportPdf();
                  },
            icon: const Icon(Icons.picture_as_pdf_outlined),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Ancêtres', icon: Icon(Icons.account_tree_outlined)),
            Tab(text: 'Descendants', icon: Icon(Icons.schema_outlined)),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _root == null
              ? const Center(child: Text('Pigeon introuvable'))
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _AncestorsView(
                      key: _ancestorsKey,
                      root: _root!,
                      byId: _byId,
                      maxGenerations: _maxGenerations,
                      onNodeTap: _openPedigree,
                    ),
                    _DescendantsView(
                      root: _root!,
                      all: _all,
                      byId: _byId,
                      onNodeTap: _openPedigree,
                    ),
                  ],
                ),
    );
  }

  void _openPedigree(Pigeon pigeon) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PedigreeScreen(pigeonId: pigeon.id),
      ),
    );
  }
}

class _AncestorsView extends StatefulWidget {
  const _AncestorsView({
    super.key,
    required this.root,
    required this.byId,
    required this.maxGenerations,
    required this.onNodeTap,
  });

  final Pigeon root;
  final Map<String, Pigeon> byId;
  final int maxGenerations;
  final void Function(Pigeon pigeon) onNodeTap;

  @override
  State<_AncestorsView> createState() => _AncestorsViewState();
}

class _AncestorsViewState extends State<_AncestorsView> {
  static const double _minScale = 0.25;
  static const double _maxScale = 2.5;

  final TransformationController _controller = TransformationController();
  bool _fitApplied = false;

  final GlobalKey _diagramKey = GlobalKey();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setScale(double scale) {
    final clamped = scale.clamp(_minScale, _maxScale);
    _controller.value = Matrix4.identity()..scale(clamped);
  }

  void _zoomBy(double factor) {
    final current = _controller.value.getMaxScaleOnAxis();
    _setScale(current * factor);
  }

  Future<Uint8List> _captureDiagramPng({double pixelRatio = 3}) async {
    final boundary =
        _diagramKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      throw Exception('Diagramme introuvable pour export PDF');
    }

    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw Exception('Impossible de capturer le diagramme');
    }
    return byteData.buffer.asUint8List();
  }

  Future<Map<String, String>> _loadLoftInfo() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'loft_name': prefs.getString('loft_name') ?? 'Mon Colombier',
      'breeder_name': prefs.getString('breeder_name') ?? 'Éleveur',
      'loft_address': prefs.getString('loft_address') ?? '',
      'loft_phone': prefs.getString('loft_phone') ?? '',
      'loft_email': prefs.getString('loft_email') ?? '',
      'loft_license_number': prefs.getString('loft_license_number') ?? '',
      'loft_federation': prefs.getString('loft_federation') ?? '',
      'loft_city': prefs.getString('loft_city') ?? '',
      'loft_country': prefs.getString('loft_country') ?? '',
      'loft_latitude': prefs.getString('loft_latitude') ?? '',
      'loft_longitude': prefs.getString('loft_longitude') ?? '',
    };
  }

  Future<Uint8List?> _loadLogoBytes() async {
    try {
      final data = await rootBundle.load('assets/images/logo_360_loft.png');
      return data.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  Future<void> exportPdf() async {
    try {
      final diagramPng = await _captureDiagramPng();
      final loft = await _loadLoftInfo();
      final logoBytes = await _loadLogoBytes();

      final doc = pw.Document();
      final editionYear = DateTime.now().year;

      final logo = logoBytes == null ? null : pw.MemoryImage(logoBytes);
      final diagram = pw.MemoryImage(diagramPng);

      final root = widget.root;
      final pigeonTitle = root.name ?? root.ringNumber;

      String genderLabel;
      if (root.gender == 'Mâle') {
        genderLabel = 'Mâle';
      } else if (root.gender == 'Femelle') {
        genderLabel = 'Femelle';
      } else {
        genderLabel = 'Inconnu';
      }

      String birthLabel;
      final birth = root.birthDate;
      if (birth == null) {
        birthLabel = 'Non renseignée';
      } else {
        final dd = birth.day.toString().padLeft(2, '0');
        final mm = birth.month.toString().padLeft(2, '0');
        birthLabel = '$dd/$mm/${birth.year}';
      }

      final locationLine = [
        loft['loft_city'] ?? '',
        loft['loft_country'] ?? '',
      ].where((e) => e.trim().isNotEmpty).join(' • ');

      final lat = (loft['loft_latitude'] ?? '').trim();
      final lng = (loft['loft_longitude'] ?? '').trim();
      final coordsLine = [
        lat.isEmpty ? '' : 'Lat: $lat',
        lng.isEmpty ? '' : 'Lng: $lng',
      ].where((e) => e.trim().isNotEmpty).join(' • ');

      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4.landscape,
          margin: const pw.EdgeInsets.all(22),
          build: (context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Container(
                      width: 190,
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          if (logo != null)
                            pw.Image(logo, width: 150, height: 45, fit: pw.BoxFit.contain)
                          else
                            pw.Text(
                              '360 Loft',
                              style: pw.TextStyle(
                                fontSize: 20,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          pw.SizedBox(height: 8),
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                              vertical: 6,
                              horizontal: 10,
                            ),
                            decoration: pw.BoxDecoration(
                              border: pw.Border.all(
                                color: PdfColors.green,
                                width: 1.2,
                              ),
                              borderRadius: pw.BorderRadius.circular(10),
                              color: PdfColors.green50,
                            ),
                            child: pw.Row(
                              mainAxisSize: pw.MainAxisSize.min,
                              children: [
                                pw.Text(
                                  'CERTIFIED',
                                  style: pw.TextStyle(
                                    fontSize: 10,
                                    letterSpacing: 1.2,
                                    fontWeight: pw.FontWeight.bold,
                                    color: PdfColors.green900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    pw.SizedBox(width: 14),
                    pw.Expanded(
                      child: pw.Container(
                        padding: const pw.EdgeInsets.all(12),
                        decoration: pw.BoxDecoration(
                          color: PdfColors.grey100,
                          borderRadius: pw.BorderRadius.circular(10),
                          border: pw.Border.all(color: PdfColors.grey300),
                        ),
                        child: pw.Row(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Expanded(
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Text(
                                    loft['loft_name'] ?? 'Mon Colombier',
                                    style: pw.TextStyle(
                                      fontSize: 16,
                                      fontWeight: pw.FontWeight.bold,
                                    ),
                                  ),
                                  pw.SizedBox(height: 2),
                                  pw.Text(
                                    loft['breeder_name'] ?? 'Éleveur',
                                    style: const pw.TextStyle(fontSize: 11),
                                  ),
                                  pw.SizedBox(height: 6),
                                  if ((loft['loft_address'] ?? '').trim().isNotEmpty)
                                    pw.Text(loft['loft_address']!, style: const pw.TextStyle(fontSize: 10)),
                                  if (locationLine.isNotEmpty)
                                    pw.Text(locationLine, style: const pw.TextStyle(fontSize: 10)),
                                  if (coordsLine.isNotEmpty)
                                    pw.Text(coordsLine, style: const pw.TextStyle(fontSize: 10)),
                                  pw.SizedBox(height: 6),
                                  pw.Wrap(
                                    spacing: 10,
                                    runSpacing: 2,
                                    children: [
                                      if ((loft['loft_phone'] ?? '').trim().isNotEmpty)
                                        pw.Text('Tél: ${loft['loft_phone']}', style: const pw.TextStyle(fontSize: 10)),
                                      if ((loft['loft_email'] ?? '').trim().isNotEmpty)
                                        pw.Text('Email: ${loft['loft_email']}', style: const pw.TextStyle(fontSize: 10)),
                                    ],
                                  ),
                                  pw.SizedBox(height: 4),
                                  pw.Wrap(
                                    spacing: 10,
                                    runSpacing: 2,
                                    children: [
                                      if ((loft['loft_license_number'] ?? '').trim().isNotEmpty)
                                        pw.Text('Licence: ${loft['loft_license_number']}', style: const pw.TextStyle(fontSize: 10)),
                                      if ((loft['loft_federation'] ?? '').trim().isNotEmpty)
                                        pw.Text('Fédération: ${loft['loft_federation']}', style: const pw.TextStyle(fontSize: 10)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            pw.SizedBox(width: 12),
                            pw.Container(
                              width: 220,
                              padding: const pw.EdgeInsets.all(10),
                              decoration: pw.BoxDecoration(
                                color: PdfColors.white,
                                borderRadius: pw.BorderRadius.circular(10),
                                border: pw.Border.all(color: PdfColors.grey300),
                              ),
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Text(
                                    'Pigeon',
                                    style: pw.TextStyle(
                                      fontSize: 12,
                                      fontWeight: pw.FontWeight.bold,
                                    ),
                                  ),
                                  pw.SizedBox(height: 6),
                                  pw.Text('Nom: $pigeonTitle', style: const pw.TextStyle(fontSize: 10)),
                                  pw.Text('Bague: ${root.ringNumber}', style: const pw.TextStyle(fontSize: 10)),
                                  pw.Text('Année: ${root.ringYear}', style: const pw.TextStyle(fontSize: 10)),
                                  pw.Text('Sexe: $genderLabel', style: const pw.TextStyle(fontSize: 10)),
                                  pw.Text('Naissance: $birthLabel', style: const pw.TextStyle(fontSize: 10)),
                                  pw.Text('Couleur: ${root.color}', style: const pw.TextStyle(fontSize: 10)),
                                  pw.Text('Race: ${root.breed}', style: const pw.TextStyle(fontSize: 10)),
                                  pw.Text('Statut: ${root.lifeStatus}', style: const pw.TextStyle(fontSize: 10)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 14),
                pw.Expanded(
                  child: pw.Container(
                    decoration: pw.BoxDecoration(
                      color: PdfColors.white,
                      border: pw.Border.all(color: PdfColors.grey300),
                      borderRadius: pw.BorderRadius.circular(10),
                    ),
                    padding: const pw.EdgeInsets.all(10),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                      children: [
                        pw.Text(
                          'Pedigree — Diagramme des ancêtres',
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 10),
                        pw.Expanded(
                          child: pw.Image(
                            diagram,
                            fit: pw.BoxFit.contain,
                            alignment: pw.Alignment.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Row(
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        '© $editionYear 360 Loft — Document généré automatiquement',
                        style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                      ),
                    ),
                    pw.Container(
                      width: 260,
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('Signature:', style: const pw.TextStyle(fontSize: 9)),
                          pw.SizedBox(height: 14),
                          pw.Container(height: 1, color: PdfColors.grey600),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      );

      await Printing.layoutPdf(
        onLayout: (_) async => doc.save(),
        name: 'pedigree_${root.ringNumber}_$editionYear.pdf',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur export PDF: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final layout = _PedigreeLayout.compute(
      root: widget.root,
      byId: widget.byId,
      maxGenerations: widget.maxGenerations,
    );

    final tree = RepaintBoundary(
      key: _diagramKey,
      child: Center(
        child: SizedBox(
          width: layout.canvasSize.width,
          height: layout.canvasSize.height,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _PedigreeLinesPainter(
                    edges: layout.edges,
                  ),
                ),
              ),
              for (final placed in layout.nodes)
                Positioned(
                  left: placed.rect.left,
                  top: placed.rect.top,
                  width: placed.rect.width,
                  height: placed.rect.height,
                  child: _PedigreeNodeCard(
                    pigeon: placed.pigeon,
                    placeholderLabel: placed.placeholderLabel,
                    onTap: () => widget.onNodeTap(placed.pigeon!),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (!_fitApplied &&
            constraints.maxWidth.isFinite &&
            constraints.maxHeight.isFinite) {
          final scaleX = constraints.maxWidth / layout.canvasSize.width;
          final scaleY = constraints.maxHeight / layout.canvasSize.height;
          final fit = math.min(scaleX, scaleY) * 0.98;
          _fitApplied = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _setScale(fit);
          });
        }

        return Stack(
          children: [
            InteractiveViewer(
              boundaryMargin: const EdgeInsets.all(64),
              minScale: _minScale,
              maxScale: _maxScale,
              transformationController: _controller,
              child: tree,
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: Column(
                children: [
                  FloatingActionButton.small(
                    heroTag: 'pedigree_zoom_in',
                    onPressed: () => _zoomBy(1.2),
                    child: const Icon(Icons.add),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton.small(
                    heroTag: 'pedigree_zoom_out',
                    onPressed: () => _zoomBy(1 / 1.2),
                    child: const Icon(Icons.remove),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton.small(
                    heroTag: 'pedigree_zoom_reset',
                    onPressed: () {
                      _fitApplied = false;
                      _setScale(1.0);
                      setState(() {});
                    },
                    child: const Icon(Icons.center_focus_strong),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DescendantsView extends StatelessWidget {
  const _DescendantsView({
    required this.root,
    required this.all,
    required this.byId,
    required this.onNodeTap,
  });

  final Pigeon root;
  final List<Pigeon> all;
  final Map<String, Pigeon> byId;
  final void Function(Pigeon pigeon) onNodeTap;

  @override
  Widget build(BuildContext context) {
    final tree = _DescendantsTree.build(root: root, all: all, maxDepth: 4);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionHeader(
          title: 'Descendants',
          subtitle: 'Clique sur un pigeon pour ouvrir son pedigree',
        ),
        const SizedBox(height: 12),
        if (tree.children.isEmpty)
          const _EmptyState(
            title: 'Aucun descendant trouvé',
            subtitle: 'Ajoute des liens père/mère pour construire la descendance.',
          )
        else
          _DescendantsNodeWidget(
            node: tree,
            byId: byId,
            onTap: onNodeTap,
          ),
      ],
    );
  }
}

class _DescendantsNodeWidget extends StatelessWidget {
  const _DescendantsNodeWidget({
    required this.node,
    required this.byId,
    required this.onTap,
  });

  final _DescendantsTree node;
  final Map<String, Pigeon> byId;
  final void Function(Pigeon pigeon) onTap;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(left: 16),
      initiallyExpanded: node.depth == 0,
      title: _InlinePigeonTile(
        pigeon: node.pigeon,
        onTap: () => onTap(node.pigeon),
      ),
      children: [
        for (final child in node.children)
          _DescendantsNodeWidget(
            node: child,
            byId: byId,
            onTap: onTap,
          ),
      ],
    );
  }
}

class _InlinePigeonTile extends StatelessWidget {
  const _InlinePigeonTile({
    required this.pigeon,
    required this.onTap,
  });

  final Pigeon pigeon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = pigeon.name ?? pigeon.ringNumber;

    final accent = pigeon.gender == 'Mâle'
        ? AppColors.navy
        : pigeon.gender == 'Femelle'
            ? AppColors.teal
            : AppColors.textMuted;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: accent.withOpacity(0.25)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              _SmallAvatar(pigeon: pigeon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Bague: ${pigeon.ringNumber} (${pigeon.ringYear})',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallAvatar extends StatelessWidget {
  const _SmallAvatar({required this.pigeon});

  final Pigeon pigeon;

  @override
  Widget build(BuildContext context) {
    final provider = imageProviderFromPath(pigeon.imagePath);
    final icon = pigeon.gender == 'Mâle'
        ? Icons.male
        : pigeon.gender == 'Femelle'
            ? Icons.female
            : Icons.help_outline;

    return CircleAvatar(
      radius: 18,
      backgroundColor: pigeon.gender == 'Mâle'
          ? AppColors.navy.withOpacity(0.10)
          : AppColors.teal.withOpacity(0.12),
      backgroundImage: provider,
      child: provider != null
          ? null
          : Icon(
              icon,
              color: pigeon.gender == 'Mâle' ? AppColors.navy : AppColors.teal,
              size: 18,
            ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(color: AppColors.textMuted),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.navy.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.navy.withOpacity(0.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _PedigreeNodeCard extends StatelessWidget {
  const _PedigreeNodeCard({
    required this.pigeon,
    required this.placeholderLabel,
    required this.onTap,
  });

  final Pigeon? pigeon;
  final String placeholderLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final provider = imageProviderFromPath(pigeon!.imagePath);
    final genderLabel = pigeon!.gender == 'Mâle'
        ? 'Mâle'
        : pigeon!.gender == 'Femelle'
            ? 'Femelle'
            : 'Inconnu';

    final genderIcon = pigeon!.gender == 'Mâle'
        ? Icons.male
        : pigeon!.gender == 'Femelle'
            ? Icons.female
            : Icons.help_outline;

    final accent = pigeon!.gender == 'Mâle'
        ? AppColors.navy
        : pigeon!.gender == 'Femelle'
            ? AppColors.teal
            : AppColors.textMuted;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: accent.withOpacity(0.30)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: accent.withOpacity(0.12),
                backgroundImage: provider,
                child: provider == null
                    ? Icon(
                        genderIcon,
                        size: 18,
                        color: accent,
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${pigeon!.ringNumber} • ${pigeon!.ringYear}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          genderLabel,
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                            height: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NodeBadge extends StatelessWidget {
  const _NodeBadge({required this.pigeon});

  final Pigeon? pigeon;

  @override
  Widget build(BuildContext context) {
    if (pigeon == null) {
      return Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.textMuted.withOpacity(0.25),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.remove, size: 16),
      );
    }

    final icon = pigeon!.gender == 'Mâle'
        ? Icons.male
        : pigeon!.gender == 'Femelle'
            ? Icons.female
            : Icons.help_outline;

    final color = pigeon!.gender == 'Mâle' ? AppColors.navy : AppColors.teal;

    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 16, color: color),
    );
  }
}

class _PlacedNode {
  const _PlacedNode({
    required this.rect,
    required this.pigeon,
    required this.placeholderLabel,
  });

  final Rect rect;
  final Pigeon? pigeon;
  final String placeholderLabel;
}

class _Edge {
  const _Edge(this.from, this.to);

  final Offset from;
  final Offset to;
}

class _PedigreeLayout {
  const _PedigreeLayout({
    required this.canvasSize,
    required this.nodes,
    required this.edges,
  });

  final Size canvasSize;
  final List<_PlacedNode> nodes;
  final List<_Edge> edges;

  static _PedigreeLayout compute({
    required Pigeon root,
    required Map<String, Pigeon> byId,
    required int maxGenerations,
  }) {
    const double nodeW = 200;
    const double nodeH = 72;
    const double colGap = 60;
    const double rowGap = 22;

    final levels = maxGenerations;
    final maxNodes = math.pow(2, levels - 1).toInt();

    final height = (maxNodes * nodeH) + ((maxNodes - 1) * rowGap) + 48;
    final width = (levels * nodeW) + ((levels - 1) * colGap) + 48;

    final canvas = Size(width, height);

    double yFor(int gen, int index) {
      final count = math.pow(2, gen).toInt();
      final block = height / count;
      return (block * index) + (block / 2) - (nodeH / 2);
    }

    double xFor(int gen) {
      return 24 + gen * (nodeW + colGap);
    }

    Pigeon? ancestorAt(List<int> path) {
      Pigeon current = root;
      for (final step in path) {
        final id = step == 0 ? current.fatherId : current.motherId;
        if (id == null) return null;
        final next = byId[id];
        if (next == null) return null;
        current = next;
      }
      return current;
    }

    final nodes = <_PlacedNode>[];
    final edges = <_Edge>[];

    for (int gen = 0; gen < levels; gen++) {
      final count = math.pow(2, gen).toInt();
      for (int idx = 0; idx < count; idx++) {
        final path = _indexToPath(gen: gen, index: idx);
        final pigeon = ancestorAt(path);
        if (pigeon == null) continue;
        final x = xFor(gen);
        final y = yFor(gen, idx);

        final rect = Rect.fromLTWH(x, y, nodeW, nodeH);
        nodes.add(
          _PlacedNode(
            rect: rect,
            pigeon: pigeon,
            placeholderLabel: '',
          ),
        );

        if (gen > 0) {
          final parentIdx = idx ~/ 2;
          final parentPath = _indexToPath(gen: gen - 1, index: parentIdx);
          final parent = ancestorAt(parentPath);
          if (parent != null) {
            final parentX = xFor(gen - 1);
            final parentY = yFor(gen - 1, parentIdx);
            final from = Offset(parentX + nodeW, parentY + nodeH / 2);
            final to = Offset(x, y + nodeH / 2);
            edges.add(_Edge(from, to));
          }
        }
      }
    }

    return _PedigreeLayout(canvasSize: canvas, nodes: nodes, edges: edges);
  }

  static List<int> _indexToPath({required int gen, required int index}) {
    final path = <int>[];
    for (int g = gen - 1; g >= 0; g--) {
      final bit = (index >> g) & 1;
      path.add(bit);
    }
    return path;
  }
}

class _PedigreeLinesPainter extends CustomPainter {
  const _PedigreeLinesPainter({required this.edges});

  final List<_Edge> edges;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textMuted.withOpacity(0.55)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    for (final e in edges) {
      final midX = (e.from.dx + e.to.dx) / 2;
      final path = Path()
        ..moveTo(e.from.dx, e.from.dy)
        ..lineTo(midX, e.from.dy)
        ..lineTo(midX, e.to.dy)
        ..lineTo(e.to.dx, e.to.dy);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PedigreeLinesPainter oldDelegate) {
    return oldDelegate.edges != edges;
  }
}

class _DescendantsTree {
  const _DescendantsTree({
    required this.pigeon,
    required this.depth,
    required this.children,
  });

  final Pigeon pigeon;
  final int depth;
  final List<_DescendantsTree> children;

  static _DescendantsTree build({
    required Pigeon root,
    required List<Pigeon> all,
    required int maxDepth,
  }) {
    final byParent = <String, List<Pigeon>>{};
    for (final p in all) {
      final f = p.fatherId;
      final m = p.motherId;
      if (f != null) {
        (byParent[f] ??= []).add(p);
      }
      if (m != null) {
        (byParent[m] ??= []).add(p);
      }
    }

    _DescendantsTree walk(Pigeon current, int depth, Set<String> visited) {
      if (depth >= maxDepth) {
        return _DescendantsTree(pigeon: current, depth: depth, children: const []);
      }

      final kids = (byParent[current.id] ?? const [])
          .where((k) => !visited.contains(k.id))
          .toList();
      kids.sort((a, b) => a.ringNumber.compareTo(b.ringNumber));

      final nextVisited = {...visited, current.id};
      final children = kids
          .map((k) => walk(k, depth + 1, nextVisited))
          .toList(growable: false);

      return _DescendantsTree(pigeon: current, depth: depth, children: children);
    }

    return walk(root, 0, <String>{});
  }
}
