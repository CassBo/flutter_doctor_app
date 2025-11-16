
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'chat_screen.dart'; // Import the new chat screen

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  // Static list of chats
  final List<Map<String, String>> _chats = [
    {
      'name': 'Dr. John Doe',
      'message': 'Hello! How are you feeling today?',
      'time': '10:30 AM',
      'avatar': 'JD',
    },
    {
      'name': 'Dr. Jane Smith',
      'message': 'Here are your test results.',
      'time': 'Yesterday',
      'avatar': 'JS',
    },
    {
      'name': 'Dr. Emily White',
      'message': 'Please remember to take your medication.',
      'time': '2 days ago',
      'avatar': 'EW',
    },
  ];

  Future<void> _handleRefresh() async {
    // Simulate fetching data
    await Future.delayed(const Duration(seconds: 2));
    setState(() {});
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
          child: ListView.builder(
            itemCount: _chats.length,
            itemBuilder: (context, index) {
              final chat = _chats[index];
              return CupertinoListTile(
                leading: CircleAvatar(
                  child: Text(chat['avatar']!),
                ),
                title: Text(chat['name']!),
                subtitle: Text(chat['message']!),
                trailing: Text(chat['time']!),
                onTap: () {
                  Navigator.push(
                    context,
                    CupertinoPageRoute(
                      builder: (context) => ChatScreen(doctorName: chat['name']!),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

// Using CupertinoListTile to maintain the iOS style
class CupertinoListTile extends StatelessWidget {
  final Widget leading;
  final Widget title;
  final Widget subtitle;
  final Widget trailing;
  final VoidCallback onTap;

  const CupertinoListTile({
    super.key,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: CupertinoColors.separator,
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title,
                  const SizedBox(height: 2),
                  subtitle,
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
