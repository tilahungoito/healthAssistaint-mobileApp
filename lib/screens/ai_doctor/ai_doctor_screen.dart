import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/language_provider.dart';
import '../../services/ai_doctor_service.dart';

class AIDoctorScreen extends StatefulWidget {
  final AIDoctorService aiDoctorService;

  const AIDoctorScreen({super.key, required this.aiDoctorService});

  @override
  State<AIDoctorScreen> createState() => _AIDoctorScreenState();
}

class _AIDoctorScreenState extends State<AIDoctorScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  List<Map<String, dynamic>> _messages = [];
  String? _sessionId;
  bool _isLoading = false;
  bool _isActive = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _startConsultation() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      final languageProvider =
          Provider.of<LanguageProvider>(context, listen: false);
      final response = await widget.aiDoctorService.startConsultation(
        language: languageProvider.currentLanguage,
      );

      if (!mounted) return;
      setState(() {
        _sessionId = response['sessionId'] as String?;
        _isActive = true;
        _messages = [];
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to start consultation: $e')),
        );
      }
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty || _sessionId == null) return;
    if (!mounted) return;

    final message = _messageController.text.trim();
    _messageController.clear();

    if (!mounted) return;
    setState(() {
      _messages.add({
        'role': 'user',
        'content': message,
        'timestamp': DateTime.now(),
      });
      _isLoading = true;
    });

    _scrollToBottom();

    try {
      final languageProvider =
          Provider.of<LanguageProvider>(context, listen: false);
      final response = await widget.aiDoctorService.sendMessage(
        sessionId: _sessionId!,
        message: message,
        language: languageProvider.currentLanguage,
      );

      if (!mounted) return;
      
      // Safely extract response content
      String responseContent = 'No response';
      if (response['response'] != null) {
        final responseValue = response['response'];
        if (responseValue is String && responseValue.isNotEmpty) {
          responseContent = responseValue;
        } else if (responseValue is Map) {
          responseContent = responseValue.toString();
        }
      } else if (response['message'] != null) {
        final messageValue = response['message'];
        if (messageValue is String && messageValue.isNotEmpty) {
          responseContent = messageValue;
        }
      } else if (response['text'] != null) {
        final textValue = response['text'];
        if (textValue is String && textValue.isNotEmpty) {
          responseContent = textValue;
        }
      }
      
      setState(() {
        _messages.add({
          'role': 'assistant',
          'content': responseContent,
          'timestamp': DateTime.now(),
        });
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send message: $e')),
        );
      }
    }

    _scrollToBottom();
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

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A), // Dark background
      body: Column(
        children: [
          // Header with Doctor Info
          if (_isActive)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: const Color(0xFF1A1A1A),
              child: Row(
                children: [
                  // Doctor Avatar
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.medical_services,
                      color: Colors.green[700],
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Doctor Name and Status
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Dr. AI Consultant',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Online Now',
                              style: TextStyle(
                                color: Colors.green,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Video and Phone Icons
                  IconButton(
                    icon: const Icon(Icons.videocam, color: Colors.white),
                    onPressed: () {
                      // Video call functionality
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.phone, color: Colors.white),
                    onPressed: () {
                      // Phone call functionality
                    },
                  ),
                ],
              ),
            ),
          
          // Chat Messages
          Expanded(
            child: _isActive
                ? ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16.0),
                    itemCount: _messages.length + (_isLoading ? 1 : 0) + 1, // +1 for timestamp
                    itemBuilder: (context, index) {
                      // Show timestamp at the beginning
                      if (index == 0 && _messages.isNotEmpty) {
                        final firstMessage = _messages.first;
                        final timestamp = firstMessage['timestamp'] as DateTime? ?? DateTime.now();
                        return Center(
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.grey[800],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Today, ${_formatTime(timestamp)}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        );
                      }

                      final messageIndex = index - 1;
                      
                      if (messageIndex == _messages.length) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16.0),
                            child: CircularProgressIndicator(
                              color: Colors.green,
                            ),
                          ),
                        );
                      }

                      final message = _messages[messageIndex];
                      final isUser = message['role'] == 'user';
                      final timestamp = message['timestamp'] as DateTime? ?? DateTime.now();

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          mainAxisAlignment:
                              isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Doctor Avatar (left side)
                            if (!isUser) ...[
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: Colors.green[700],
                                child: const Icon(
                                  Icons.medical_services,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            
                            // Message Bubble
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isUser
                                      ? Colors.green[400] // Brighter green for user
                                      : Colors.green[900], // Dark green for doctor
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      message['content'] as String,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                      ),
                                    ),
                                    if (isUser) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        'Read ${_formatTime(timestamp)}',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            
                            // User Avatar (right side)
                            if (isUser) ...[
                              const SizedBox(width: 8),
                              const CircleAvatar(
                                radius: 16,
                                backgroundColor: Colors.blue,
                                child: Icon(
                                  Icons.person,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  )
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 64,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'AI Doctor Consultation',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: _isLoading ? null : _startConsultation,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green[700],
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Start Consultation'),
                        ),
                      ],
                    ),
                  ),
          ),
          
          // Input Area
          if (_isActive)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        // Plus Button
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline,
                              color: Colors.white),
                          onPressed: () {
                            // Show options menu
                          },
                        ),
                        // Text Input
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.green[900],
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: TextField(
                              controller: _messageController,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: 'Ask about your health...',
                                hintStyle: TextStyle(color: Colors.grey[400]),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                              onSubmitted: (_) => _sendMessage(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Microphone Button
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.green[700],
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.mic, color: Colors.white),
                            onPressed: () {
                              // Voice input functionality
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Hint Text
                    const Text(
                      'Hold to speak • Tap to type',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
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
}
