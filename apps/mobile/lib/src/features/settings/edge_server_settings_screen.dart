import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../app/theme.dart';
import '../../core/networking/edge_api_client.dart';
import '../../core/networking/edge_server_settings.dart';
import '../../core/networking/learning_api_client.dart';
import '../learning_session/learning_session_bootstrap.dart';

class EdgeServerSettingsScreen extends StatefulWidget {
  const EdgeServerSettingsScreen({super.key});

  @override
  State<EdgeServerSettingsScreen> createState() =>
      _EdgeServerSettingsScreenState();
}

class _EdgeServerSettingsScreenState extends State<EdgeServerSettingsScreen> {
  late final TextEditingController _urlController;
  bool _checking = false;
  bool _success = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(
      text: LearningSessionBootstrap.edgeBaseUrl,
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _scanQr() async {
    final scannedValue = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const _EdgeQrScannerScreen()),
    );
    if (!mounted || scannedValue == null || scannedValue.trim().isEmpty) {
      return;
    }
    _urlController.text = scannedValue.trim();
    await _checkAndSave();
  }

  Future<void> _checkAndSave() async {
    if (_checking) return;
    setState(() {
      _checking = true;
      _success = false;
      _message = null;
    });

    try {
      final baseUrl = EdgeServerSettingsStore.normalizeBaseUrl(
        _urlController.text,
      );
      final health = await EdgeApiClient(baseUrl: baseUrl).health();
      if (!health.data.readyForLearning) {
        throw const EdgeApiException(
          kind: EdgeFailureKind.unavailable,
          code: 'EDGE_NOT_READY',
          message: 'El edge respondió, pero Gemma o STT no están disponibles.',
          retryable: true,
        );
      }

      await LearningSessionBootstrap.saveEdgeBaseUrl(baseUrl);
      if (!mounted) return;
      setState(() {
        _checking = false;
        _success = true;
        _message = 'Servidor conectado y guardado para las próximas sesiones.';
        _urlController.text = baseUrl;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _success = false;
        _message = _friendlyError(error);
      });
    }
  }

  Future<void> _reset() async {
    await LearningSessionBootstrap.resetEdgeBaseUrl();
    if (!mounted) return;
    setState(() {
      _urlController.text = LearningSessionBootstrap.defaultEdgeBaseUrl;
      _success = true;
      _message = 'Se restauró la dirección incluida en el APK.';
    });
  }

  String _friendlyError(Object error) {
    if (error is EdgeApiException) return error.message;
    if (error is FormatException) return error.message;
    return 'No se pudo conectar con ese servidor. Revisa la URL y la red Wi-Fi.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDefault =
        _urlController.text == LearningSessionBootstrap.defaultEdgeBaseUrl;

    return Scaffold(
      appBar: AppBar(title: const Text('Servidor local')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Conectar al edge', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 8),
                    const Text(
                      'Esta configuración es para la persona que prepara la demo. '
                      'La app intentará usar esta dirección cuando abras una fase.',
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _urlController,
                      enabled: !_checking,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'URL del servidor',
                        hintText: 'http://192.168.1.50:8000',
                        prefixIcon: Icon(Icons.lan_rounded),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) {
                        if (_message != null) {
                          setState(() {
                            _message = null;
                            _success = false;
                          });
                        }
                      },
                      onSubmitted: (_) => _checkAndSave(),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _checking ? null : _scanQr,
                        icon: const Icon(Icons.qr_code_scanner_rounded),
                        label: const Text('Escanear QR del servidor'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _checking ? null : _checkAndSave,
                        icon: _checking
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.wifi_find_rounded),
                        label: Text(
                          _checking ? 'Probando conexión…' : 'Probar y guardar',
                        ),
                      ),
                    ),
                    if (_message != null) ...[
                      const SizedBox(height: 14),
                      Semantics(
                        liveRegion: true,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              _success
                                  ? Icons.check_circle_rounded
                                  : Icons.error_outline_rounded,
                              color: _success
                                  ? YachaiColors.success
                                  : Theme.of(context).colorScheme.error,
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(_message!)),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.settings_backup_restore_rounded),
                title: const Text('Dirección incluida en el APK'),
                subtitle: Text(LearningSessionBootstrap.defaultEdgeBaseUrl),
                trailing: isDefault
                    ? const Icon(
                        Icons.check_rounded,
                        color: YachaiColors.success,
                      )
                    : TextButton(
                        onPressed: _checking ? null : _reset,
                        child: const Text('Restaurar'),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            const _ConnectionHelpCard(),
          ],
        ),
      ),
    );
  }
}

class _ConnectionHelpCard extends StatelessWidget {
  const _ConnectionHelpCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFE8F3FF),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline_rounded, color: Color(0xFF176B87)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'El celular y el equipo del edge deben estar en la misma red Wi-Fi. '
                'En el servidor ejecuta Uvicorn con --host 0.0.0.0.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EdgeQrScannerScreen extends StatefulWidget {
  const _EdgeQrScannerScreen();

  @override
  State<_EdgeQrScannerScreen> createState() => _EdgeQrScannerScreenState();
}

class _EdgeQrScannerScreenState extends State<_EdgeQrScannerScreen> {
  final _scannerController = MobileScannerController();
  bool _handled = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue?.trim();
      if (value == null || value.isEmpty) continue;
      _handled = true;
      Navigator.of(context).pop(value);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear servidor')),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(controller: _scannerController, onDetect: _onDetect),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Text(
                  'Apunta al QR que contiene la URL del servidor edge.',
                  style: TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
