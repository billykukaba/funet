import 'package:flutter/material.dart';
import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/jarvis/jarvis_api_client.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/voice/background_voice_service.dart';

class JarvisChatPage extends StatefulWidget {
  const JarvisChatPage({super.key, this.embedded = false});

  final bool embedded;

  static void open(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const JarvisChatPage()),
    );
  }

  @override
  State<JarvisChatPage> createState() => _JarvisChatPageState();
}

class _ChatMessage {
  const _ChatMessage({required this.role, required this.text});

  final String role;
  final String text;
}

class _JarvisChatPageState extends State<JarvisChatPage> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _messages = <_ChatMessage>[
    const _ChatMessage(
      role: 'jarvis',
      text:
          'Bonjour, je suis Jarvis. Pose-moi une question sur FUNET ou discutons librement.',
    ),
  ];
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _context() {
    final tab = FunetRootScope.maybeOf(context)?.currentIndex ?? 2;
    ContextEngine.instance.updateContext(
      currentTabIndex: tab,
      currentScreen: ContextEngine.screenForTab(tab),
    );
    return ContextEngine.instance.getRealtimeState();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() {
      _messages.add(_ChatMessage(role: 'user', text: text));
      _sending = true;
    });
    _controller.clear();
    _scrollToEnd();

    final response = await const JarvisApiClient().sendChat(
      userId: MockData.currentUser.id,
      message: text,
      context: _context(),
    );

    if (!mounted) return;
    setState(() {
      _messages.add(_ChatMessage(role: 'jarvis', text: response.reply));
      _sending = false;
    });
    _scrollToEnd();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _readAloud(String text) async {
    final tts = BackgroundVoiceService.instance.textToSpeech;
    await tts.speakAndWait(text);
  }

  @override
  Widget build(BuildContext context) {
    final body = Column(
      children: [
        if (widget.embedded)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              'IA Conversationnelle · via Jarvis Core (Azure)',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.6),
              ),
            ),
          ),
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            itemCount: _messages.length,
            itemBuilder: (context, index) {
              final message = _messages[index];
              final isJarvis = message.role == 'jarvis';
              return Align(
                alignment:
                    isJarvis ? Alignment.centerLeft : Alignment.centerRight,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.82,
                  ),
                  decoration: BoxDecoration(
                    color: isJarvis
                        ? Colors.white.withOpacity(0.08)
                        : FunetColors.gold.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isJarvis
                          ? Colors.white12
                          : FunetColors.gold.withOpacity(0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message.text,
                        style: TextStyle(
                          color: isJarvis ? Colors.white : Colors.white,
                        ),
                      ),
                      if (isJarvis) ...[
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: () => _readAloud(message.text),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FunetIcon(
                                FunetSymbols.volumeUp,
                                size: 16,
                                color: FunetColors.gold.withOpacity(0.9),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Écouter',
                                style: TextStyle(
                                  color: FunetColors.gold.withOpacity(0.9),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (_sending)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => BackgroundVoiceService.instance
                      .startVoiceCommand(context),
                  icon: const FunetIcon(FunetSymbols.mic),
                  tooltip: 'Commande vocale',
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    minLines: 1,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Écris à Jarvis…',
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.06),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _sending ? null : _send,
                  icon: const FunetIcon(FunetSymbols.send),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    if (widget.embedded) {
      return body;
    }

    return Scaffold(
      backgroundColor: FunetColors.background,
      appBar: AppBar(
        title: const Text('IA Conversationnelle'),
        backgroundColor: Colors.transparent,
      ),
      body: body,
    );
  }
}
