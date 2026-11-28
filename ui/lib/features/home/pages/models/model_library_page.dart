import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:ui/services/gguf_model_library.dart';
import 'package:ui/theme/theme_context.dart';
import 'package:ui/widgets/kinetix_glass.dart';
import 'package:ui/widgets/omni_glass.dart';

class ModelLibraryPage extends StatefulWidget {
  const ModelLibraryPage({super.key, this.openLibrary = GgufModelLibrary.open});

  final Future<GgufModelLibrary> Function() openLibrary;

  @override
  State<ModelLibraryPage> createState() => _ModelLibraryPageState();
}

class _ModelLibraryPageState extends State<ModelLibraryPage> {
  final _url = TextEditingController();
  GgufModelLibrary? _library;
  List<GgufFile> _files = [];
  String? _error;
  bool _loading = true;
  bool _choosing = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    try {
      final library = await widget.openLibrary();
      final files = await library.installed();
      if (!mounted) {
        library.dispose();
        return;
      }
      _library = library..addListener(_changed);
      setState(() {
        _files = files;
        _loading = false;
        _error = null;
      });
    } catch (_) {
      if (mounted)
        setState(() {
          _loading = false;
          _error =
              'Unable to open model storage. Check available space and try again.';
        });
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _refresh() async {
    try {
      final files = await _library!.installed();
      if (mounted)
        setState(() {
          _files = files;
          _error = null;
        });
    } catch (_) {
      if (mounted)
        setState(
          () => _error =
              'Unable to refresh model storage. Reopen this page to retry.',
        );
    }
  }

  Future<void> _run(Future<void> Function(GgufModelLibrary) action) async {
    final library = _library;
    if (library == null || library.busy) return;
    setState(() => _error = null);
    try {
      await action(library);
    } on ModelTransferCancelled {
      if (mounted)
        setState(
          () => _error =
              'Transfer cancelled. Retry the same URL to resume a download.',
        );
    } on FormatException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on FileSystemException {
      if (mounted)
        setState(
          () => _error =
              'Unable to write model storage. Check free space and file access, then retry.',
        );
    } on HttpException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on StateError catch (error) {
      if (mounted) setState(() => _error = error.message.toString());
    } catch (_) {
      if (mounted)
        setState(
          () => _error =
              'The transfer could not finish. Check your connection and retry.',
        );
    } finally {
      try {
        final files = await library.installed();
        if (mounted) setState(() => _files = files);
      } catch (_) {
        if (mounted)
          setState(
            () => _error =
                'Unable to refresh model storage. Reopen this page to retry.',
          );
      }
    }
  }

  Future<void> _import() async {
    setState(() => _choosing = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['gguf'],
        withData: false,
      );
      if (!mounted || result == null) return;
      final path = result.files.single.path;
      if (path == null) {
        setState(
          () => _error =
              'This file provider could not provide a local file. Copy the file to device storage first.',
        );
        return;
      }
      await _run((library) => library.importFile(File(path)));
    } catch (_) {
      if (mounted)
        setState(() => _error = 'Unable to open the file picker. Try again.');
    } finally {
      if (mounted) setState(() => _choosing = false);
    }
  }

  Future<void> _delete(GgufFile file) async {
    final confirmed = await showOmniGlassCardSheet<bool>(
      context: context,
      builder: (context) => OmniGlassAlertDialog(
        title: const Text('Delete model?'),
        content: Text(
          '${file.name}\n\nThis permanently removes the model file from Kinetix storage.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted)
      await _run((library) => library.delete(file));
  }

  static String _size(num bytes) => bytes >= 1024 * 1024 * 1024
      ? '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GiB'
      : '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MiB';

  @override
  void dispose() {
    _library?.removeListener(_changed);
    _library?.dispose();
    _url.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = _library;
    final busy = library?.busy ?? false;
    final available = library != null && !busy && !_choosing;
    final palette = context.omniPalette;
    return Scaffold(
      appBar: const GlassAppBar(title: 'Model library'),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Opening model storage',
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      'Your models. Your device.',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Import or download GGUF files into private app storage. Downloads only start when you choose Download.',
                      style: TextStyle(color: palette.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    const GlassContainer(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline, color: KinetixColors.cyan),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'This revision has no native GGUF inference engine. Files can be managed here, but cannot yet be loaded for chat. A valid GGUF header does not guarantee device or model compatibility.',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton.icon(
                          onPressed: available ? _import : null,
                          icon: const Icon(Icons.file_open_outlined),
                          label: Text(
                            _choosing ? 'Opening picker…' : 'Import GGUF',
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: available ? _refresh : null,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Refresh files'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Download from Hugging Face',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Use a public direct /resolve/ URL. Multi-gigabyte downloads need sufficient free storage and may use mobile data. Leaving this page cancels the transfer; retrying the same URL can resume it.',
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _url,
                            enabled: available,
                            keyboardType: TextInputType.url,
                            autocorrect: false,
                            decoration: const InputDecoration(
                              labelText: 'HTTPS .gguf URL',
                              hintText:
                                  'https://huggingface.co/owner/model/resolve/main/model.gguf',
                            ),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: available
                                ? () {
                                    final uri = Uri.tryParse(_url.text.trim());
                                    if (uri == null) {
                                      setState(
                                        () => _error =
                                            'Enter a valid HTTPS Hugging Face URL.',
                                      );
                                      return;
                                    }
                                    _run((service) => service.download(uri));
                                  }
                                : null,
                            icon: const Icon(Icons.download_outlined),
                            label: const Text('Download / resume'),
                          ),
                          if (library != null && busy) ...[
                            const SizedBox(height: 20),
                            Text(
                              library.currentName ?? 'Transferring model',
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value:
                                  library.totalBytes != null &&
                                      library.totalBytes! > 0
                                  ? (library.receivedBytes /
                                            library.totalBytes!)
                                        .clamp(0.0, 1.0)
                                  : null,
                              semanticsLabel: 'Model transfer progress',
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${_size(library.receivedBytes)}${library.totalBytes == null ? '' : ' / ${_size(library.totalBytes!)}'} · ${_size(library.bytesPerSecond)}/s',
                            ),
                            TextButton.icon(
                              onPressed: library.cancel,
                              icon: const Icon(Icons.close),
                              label: const Text('Cancel transfer'),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                      if (library == null)
                        TextButton(
                          onPressed: () {
                            setState(() => _loading = true);
                            _open();
                          },
                          child: const Text('Retry storage access'),
                        ),
                    ],
                    const SizedBox(height: 28),
                    Text(
                      'Installed files · ${_files.length}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    if (_files.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          'No models yet. Import a GGUF file or download one above.',
                        ),
                      ),
                    for (final file in _files)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.memory_outlined),
                        title: Text(file.name),
                        subtitle: Text(
                          '${_size(file.bytes)} · Stored on device',
                        ),
                        trailing: IconButton(
                          tooltip: 'Delete ${file.name}',
                          onPressed: available ? () => _delete(file) : null,
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ),
                    const SizedBox(height: 24),
                    TextButton.icon(
                      onPressed: available
                          ? () async {
                              final confirmed = await showOmniGlassCardSheet<bool>(
                                context: context,
                                builder: (context) => OmniGlassAlertDialog(
                                  title: const Text(
                                    'Clear incomplete downloads?',
                                  ),
                                  content: const Text(
                                    'This frees space used by cancelled or interrupted transfers. Installed models are kept. Cleared downloads cannot be resumed.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text('Keep files'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text('Clear files'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirmed == true && mounted) {
                                await _run((service) async {
                                  await service.clearIncompleteDownloads();
                                });
                              }
                            }
                          : null,
                      icon: const Icon(Icons.cleaning_services_outlined),
                      label: const Text('Clear incomplete downloads'),
                    ),
                    Text(
                      'Storage: ${library?.directory.path ?? 'Unavailable'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
