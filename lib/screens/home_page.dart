import 'package:flutter/material.dart';

import '../widgets/floating_reactions.dart';
import '../widgets/terlinet_logo.dart';
import 'script_editor_page.dart';
import 'tutorial_video_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _start(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const ScriptEditorPage()));
  }

  void _openTutorial(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const TutorialVideoPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const Positioned.fill(child: FloatingReactions()),
          SafeArea(
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 15, left: 20),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: TerlineTLogo(),
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.all(28),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.record_voice_over_outlined,
                                size: 52,
                                color: Colors.black87,
                              ),
                              const SizedBox(height: 24),
                              Text(
                                'Fale com naturalidade.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Seu roteiro acompanha você na câmera, '
                                'para manter o olhar e a ideia no lugar.',
                                textAlign: TextAlign.center,
                                style: Theme.of(
                                  context,
                                ).textTheme.bodyLarge?.copyWith(
                                  color: Colors.black54,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 32),
                              SizedBox(
                                width: 200,
                                height: 54,
                                child: FilledButton.icon(
                                  onPressed: () => _start(context),
                                  icon: const Icon(Icons.play_arrow_rounded),
                                  label: const Text('Play'),
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: 200,
                                height: 48,
                                child: OutlinedButton.icon(
                                  onPressed: () => _openTutorial(context),
                                  icon: const Icon(Icons.help_outline_rounded),
                                  label: const Text('Como usar'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
