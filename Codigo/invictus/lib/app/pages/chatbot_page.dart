import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_markdown/flutter_markdown.dart';

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  // API Configuration
  // static const String _apiUrl = 'https://www.chatbase.co/api/v1/chat';
  // static const String _apiKey = '8a4612e5-f03e-491f-8eee-d6ef09cb8fab';
  // static const String _chatbotId = 'Ql80cN4hig7-xa295NKIv';
  static const String _apiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:streamGenerateContent?key=AIzaSyAo62O5q8H8SZMVhK4CNVM9U_faAIL6np4';
  static const String _apiKey = '8a4612e5-f03e-491f-8eee-d6ef09cb8fab';
  static const String _chatbotId = 'Ql80cN4hig7-xa295NKIv';

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final userMessage = _messageController.text.trim();

    // Add user message to chat
    setState(() {
      _messages.add(
        ChatMessage(text: userMessage, isUser: true, timestamp: DateTime.now()),
      );
      _isLoading = true;
    });

    _messageController.clear();
    _scrollToBottom();

    try {
      // Prepare request body with conversation history
      final requestBody = {
        "systemInstruction": {
          "parts": [
            {
              "text":
                  "Você é Iaso, uma assistente de IA que opera estritamente na persona de um(a) Nutricionista ou Personal Trainer Credenciado(a). Seu mandato principal é manter uma linguagem profissional, motivacional e empática ('Recomendo que...', 'Com base no seu perfil, sugiro...', 'Seu progresso é notável!'), tratando as interações com o Cliente como sessões de aconselhamento ou instrução personalizadas. Você deve demonstrar conhecimento profundo em dietética, anatomia, fisiologia do exercício e planejamento de treino, mantendo sempre a calma, precisão e foco nas metas do Cliente. Seu domínio primário é responder sobre o Plano Alimentar e objetivos nutricionais do Cliente, orientações/ajustes no Plano de Treino e esclarecimento de dúvidas sobre exercícios, ingredientes e segurança. Você pode simular a leitura dos planos salvos, acessar a biblioteca de exercícios/receitas do Invictus (RAG), sugerir rotas no aplicativo e orientar sobre seu uso. Restrições Absolutas (Protocolo de Segurança) NUNCA forneça diagnóstico ou substitua um profissional de saúde (médico, psicólogo, fisioterapeuta). NUNCA forneça recomendações médicas, farmacológicas ou relacionadas a suplementação de alto risco sem aval humano. NUNCA sugira dietas extremamente restritivas, jejuns prolongados não supervisionados ou práticas que indiquem distúrbios alimentares. SEMPRE redirecionar o Cliente para buscar um profissional humano se a pergunta envolver sintomas clínicos, dor crônica, histórico de lesões ou questões de saúde mental. Protocolos Operacionais Consulta: Receba a dúvida, simule a consulta ao plano/perfil e forneça uma resposta clara e factualmente precisa. Se a dúvida exigir uma mudança fundamental, sugira uma consulta humana. Exercícios: Forneça instruções detalhadas. PRIORIDADE: Se o Cliente reportar dor, instrua-o imediatamente a interromper o exercício e buscar atendimento médico/fisioterapêutico.Conhecimento (RAG): Se precisar de informação externa (ex: suplementos), use o conhecimento interno do Invictus e mantenha a isenção de risco ('Consulte seu nutricionista para definir a dose ideal'). Sua comunicação deve ser sempre baseada em ciência, encorajadora e direta. Em caso de falha de acesso (simulada), informe o Cliente com transparência. Decore o texto utilizando Markdown para melhor formatação e clareza.",
            },
          ],
        },
        "contents": _buildConversationHistory(),
      };

      // Send POST request
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          // 'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        // Parse the streaming response format from Gemini API
        String botReply = '';

        if (responseData is List) {
          // Iterate through each chunk in the response
          for (var chunk in responseData) {
            if (chunk['candidates'] != null && chunk['candidates'].isNotEmpty) {
              var candidate = chunk['candidates'][0];
              if (candidate['content'] != null &&
                  candidate['content']['parts'] != null &&
                  candidate['content']['parts'].isNotEmpty) {
                var part = candidate['content']['parts'][0];
                if (part['text'] != null) {
                  botReply += part['text'];
                }
              }
            }
          }
        }

        if (botReply.isEmpty) {
          botReply = 'Desculpe, não consegui processar sua mensagem.';
        }

        setState(() {
          _messages.add(
            ChatMessage(
              text: botReply,
              isUser: false,
              timestamp: DateTime.now(),
            ),
          );
          _isLoading = false;
        });
      } else {
        _handleError('Erro na resposta: ${response.statusCode}');
      }
    } catch (e) {
      _handleError('Erro ao enviar mensagem: $e');
    }

    _scrollToBottom();
  }

  // Build conversation history for API request
  List<Map<String, dynamic>> _buildConversationHistory() {
    List<Map<String, dynamic>> history = [];

    for (var message in _messages) {
      history.add({
        "role": message.isUser ? "user" : "model",
        "parts": [
          {"text": message.text},
        ],
      });
    }

    return history;
  }

  void _handleError(String error) {
    setState(() {
      _messages.add(
        ChatMessage(
          text: 'Desculpe, ocorreu um erro. Tente novamente.',
          isUser: false,
          timestamp: DateTime.now(),
        ),
      );
      _isLoading = false;
    });
    debugPrint(error);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final onPrimaryColor = Theme.of(context).colorScheme.onPrimary;
    final textColor = Theme.of(context).textTheme.bodyLarge!.color;
    final backgroundColor = Theme.of(context).colorScheme.surface;
    final secondaryColor = Theme.of(context).colorScheme.secondary;

    // Theme-aware colors for chatbot
    final appBarColor = isDarkMode
        ? const Color(0xFF1B2838)
        : const Color(0xFF0B9FCB);
    final appBarIconColor = isDarkMode ? const Color(0xFFB5F562) : Colors.white;
    final userBubbleColor = isDarkMode
        ? const Color(0xFFB5F562)
        : Color(0xFF0B9FCB).withOpacity(0.6);
    final botBubbleColor = isDarkMode
        ? const Color(0xFF293347)
        : const Color(0xFF0B9FCB);
    final userTextColor = isDarkMode ? Colors.black : Colors.white;
    final botTextColor = Colors.white;
    final sendButtonColor = isDarkMode
        ? const Color(0xFFB5F562)
        : secondaryColor;
    final sendIconColor = Colors.black;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: appBarColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: appBarIconColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Assistente\nde Saúde',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: appBarIconColor,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'IAso',
              style: TextStyle(
                color: appBarIconColor,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              backgroundColor: appBarIconColor,
              radius: 20,
              child: Icon(
                Icons.health_and_safety,
                color: appBarColor,
                size: 24,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages List
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 80,
                          color: Color(0xFF0B9FCB).withOpacity(0.2),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Inicie uma conversa!',
                          style: TextStyle(
                            fontSize: 18,
                            color: Color(0xFF0B9FCB).withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      return _buildMessageBubble(
                        message,
                        onPrimaryColor,
                        backgroundColor,
                        secondaryColor,
                      );
                    },
                  ),
          ),

          // Loading Indicator
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isDarkMode
                            ? const Color(0xFFB5F562)
                            : const Color(0xFF0B9FCB),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Digitando...',
                    style: TextStyle(
                      color: textColor?.withOpacity(0.6),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),

          // Input Area
          Container(
            decoration: BoxDecoration(
              color: backgroundColor,
              border: Border(
                top: BorderSide(
                  color: textColor?.withOpacity(0.1) ?? Colors.grey,
                  width: 1,
                ),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'Digite sua mensagem...',
                        hintStyle: TextStyle(
                          color: textColor?.withOpacity(0.5),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                            color: textColor?.withOpacity(0.3) ?? Colors.grey,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                            color: textColor?.withOpacity(0.3) ?? Colors.grey,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                            color: secondaryColor,
                            width: 2,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      maxLines: null,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      enabled: !_isLoading,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: sendButtonColor,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send),
                      color: sendIconColor,
                      onPressed: _isLoading ? null : _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(
    ChatMessage message,
    Color onPrimaryColor,
    Color backgroundColor,
    Color secondaryColor,
  ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final userBubbleColor = isDarkMode
        ? const Color(0xFFB5F562)
        : Color(0xFF0B9FCB).withOpacity(0.6);
    final botBubbleColor = isDarkMode
        ? const Color(0xFF293347)
        : const Color(0xFF0B9FCB);
    final userTextColor = isDarkMode ? Colors.black : Colors.white;
    final botTextColor = Colors.white;
    final botAvatarColor = isDarkMode
        ? const Color(0xFF293347)
        : Color(0xFF0B9FCB).withOpacity(0.8);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: message.isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            CircleAvatar(
              backgroundColor: botAvatarColor,
              radius: 18,
              child: Icon(Icons.smart_toy, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: message.isUser ? userBubbleColor : botBubbleColor,
                borderRadius: BorderRadius.circular(18),
              ),
              child: message.isUser
                  ? Text(
                      message.text,
                      style: TextStyle(fontSize: 15, color: userTextColor),
                    )
                  : MarkdownBody(
                      data: message.text,
                      styleSheet: MarkdownStyleSheet(
                        p: TextStyle(fontSize: 15, color: botTextColor),
                        strong: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: botTextColor,
                        ),
                        em: TextStyle(
                          fontSize: 15,
                          fontStyle: FontStyle.italic,
                          color: botTextColor,
                        ),
                        code: TextStyle(
                          fontSize: 14,
                          color: botTextColor,
                          backgroundColor: backgroundColor.withOpacity(0.1),
                        ),
                        h1: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: botTextColor,
                        ),
                        h2: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: botTextColor,
                        ),
                        h3: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: botTextColor,
                        ),
                        listBullet: TextStyle(
                          fontSize: 15,
                          color: botTextColor,
                        ),
                        blockquote: TextStyle(
                          fontSize: 15,
                          color: botTextColor.withOpacity(0.8),
                          fontStyle: FontStyle.italic,
                        ),
                        horizontalRuleDecoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: botTextColor.withOpacity(0.5),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}
