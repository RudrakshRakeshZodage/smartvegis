import 'package:flutter/material.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final List<Map<String, String>> _messages = [
    {'sender': 'bot', 'text': 'Hello! I am your SmartVegis assistant. \n\nI can help you with:\n• Adding Products\n• Vendor Trust Score\n• Payment Issues'}
  ];
  final TextEditingController _controller = TextEditingController();

  // Pre-defined Suggested Questions
  final List<String> _suggestedQuestions = [
    "How to add a product?",
    "What is Trust Score?",
    "How do I get paid?",
    "Contact Support",
  ];

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;
    
    setState(() {
      _messages.add({'sender': 'user', 'text': text});
      _controller.clear();
    });

    // Simulate Bot Response with passing "working" logic
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() {
        _messages.add({'sender': 'bot', 'text': _getBotResponse(text)});
      });
    });
  }

  String _getBotResponse(String input) {
    final lowerInput = input.toLowerCase();
    
    // Greeting
    if (lowerInput.contains('hello') || lowerInput.contains('hi')) {
      return "Hello! How can I help you manage your vegetable business today?";
    }
    // Features & Navigation
    if (lowerInput.contains('add') || lowerInput.contains('product')) {
      return "To add a new item:\n1. Tap 'Add Product' in the bottom menu.\n2. Enter details (e.g., 'Tomato', '40/kg').\n3. Tap 'Save Product'.";
    } 
    // Trust Score Logic
    if (lowerInput.contains('trust') || lowerInput.contains('score')) {
      return "Trust Score increases when:\n• You fulfill orders quickly.\n• Customers rate you 5 stars.\n• You maintain good stock levels.\n\nA high score (90+) gets you featured on the User Home Screen!";
    }
    // Payments
    if (lowerInput.contains('paid') || lowerInput.contains('money') || lowerInput.contains('withdraw')) {
      return "• Payments are settled every Wednesday.\n• Minimum withdrawal is ₹500.\n• Go to Profile -> Bank Details to update your account.";
    }
    // Support
    if (lowerInput.contains('support') || lowerInput.contains('help') || lowerInput.contains('contact')) {
      return "Need human help?\n📞 Call: +91-9876543210\n📧 Email: vendor@smartvegis.com\nWe are available 9 AM - 6 PM.";
    }
    // Issues
    if (lowerInput.contains('issue') || lowerInput.contains('bug') || lowerInput.contains('problem')) {
      return "I'm sorry you're facing an issue. Please report it using the 'Support' chip or restart the app.";
    }

    return "I didn't quite catch that. Try asking about 'products', 'payments', or 'trust score'.";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Smart Assistant')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['sender'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.green[100] : Colors.grey[200],
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
                        bottomRight: isUser ? Radius.zero : const Radius.circular(16),
                      ),
                    ),
                    child: Text(msg['text']!, style: const TextStyle(fontSize: 15)),
                  ),
                );
              },
            ),
          ),
          
          // Suggested Question Chips
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: _suggestedQuestions.map((q) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: ActionChip(
                    label: Text(q),
                    backgroundColor: Colors.green[50],
                    labelStyle: const TextStyle(color: Colors.green),
                    onPressed: () => _sendMessage(q),
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 1),

          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onSubmitted: _sendMessage,
                    decoration: InputDecoration(
                      hintText: 'Ask me anything...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(25)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                      fillColor: Colors.grey[100],
                      filled: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: Colors.green,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: () => _sendMessage(_controller.text),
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
