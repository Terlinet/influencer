import 'package:flutter/material.dart';

import 'teleprompter_page.dart';

class ScriptEditorPage extends StatefulWidget {
  const ScriptEditorPage({super.key});

  @override
  State<ScriptEditorPage> createState() => _ScriptEditorPageState();
}

class _ScriptEditorPageState extends State<ScriptEditorPage> {
  final TextEditingController _scriptController = TextEditingController();

  @override
  void dispose() {
    _scriptController.dispose();
    super.dispose();
  }

  void _openTeleprompter() {
    final script = _scriptController.text.trim();
    if (script.isEmpty) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => TeleprompterPage(script: script)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasScript = _scriptController.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text('Seu roteiro'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'O que você vai apresentar?',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Digite ou cole o texto que aparecerá na câmera.',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: TextField(
                  controller: _scriptController,
                  onChanged: (_) => setState(() {}),
                  autofocus: true,
                  autocorrect: true,
                  enableSuggestions: true,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  textAlignVertical: TextAlignVertical.top,
                  maxLines: null,
                  expands: true,
                  decoration: InputDecoration(
                    hintText: 'Escreva ou cole seu roteiro aqui...',
                    alignLabelWithHint: true,
                    filled: true,
                    fillColor: const Color(0xFFF6F6F6),
                    contentPadding: const EdgeInsets.all(18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'A correção do teclado pode sugerir ajustes durante a digitação.',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.black54),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  onPressed: hasScript ? _openTeleprompter : null,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Abrir câmera'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
