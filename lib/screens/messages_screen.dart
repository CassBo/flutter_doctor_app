
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  bool _notificationsEnabled = true;
  final TextEditingController _messageController = TextEditingController();

  // Function to simulate fetching data from a cloud source
  Future<void> _handleRefresh() async {
    // TODO: Implement actual data fetching from Firebase or another cloud source
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      // Update your UI with the new data
    });
  }

  // Function to simulate sending a message
  void _sendMessage() {
    if (_messageController.text.isNotEmpty) {
      // TODO: Implement actual message sending to Firebase
      print('Sending message: ${_messageController.text}');
      _messageController.clear();
      // Show a confirmation dialog
      showCupertinoDialog(
        context: context,
        builder: (BuildContext context) => CupertinoAlertDialog(
          title: const Text('Message Sent'),
          content: const Text('Your message has been sent successfully.'),
          actions: <CupertinoDialogAction>[
            CupertinoDialogAction(
              child: const Text('OK'),
              onPressed: () {
                Navigator.pop(context);
              },
            )
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Messages'),
      ),
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: _handleRefresh,
          child: ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Notifications',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Enable Notifications'),
                        CupertinoSwitch(
                          value: _notificationsEnabled,
                          onChanged: (bool value) {
                            setState(() {
                              _notificationsEnabled = value;
                              // TODO: Update notification preference in Firebase
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Send a Message',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    CupertinoTextField(
                      controller: _messageController,
                      placeholder: 'Enter your message...',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: CupertinoButton.filled(
                        onPressed: _sendMessage,
                        child: const Text('Send'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
