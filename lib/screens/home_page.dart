import 'package:flutter/material.dart';

// ------------------------------------------------------------------
// Model Class
// ------------------------------------------------------------------

class ChatUser {
  final String uid; // Unique ID for Firebase
  final String name;
  final String lastMessage;
  final String time;
  final bool isOnline;
  final String avatarUrl;
  final int unreadCount; // New property for unread messages

  ChatUser({
    required this.uid,
    required this.name,
    required this.lastMessage,
    required this.time,
    this.isOnline = false,
    String? avatarUrl, // Make it nullable and optional
    this.unreadCount = 0, // Default to 0 unread messages
  }) : this.avatarUrl = avatarUrl ?? 'https://i.pravatar.cc/150?u=$uid';

  // A factory constructor to create a ChatUser from a Firebase DocumentSnapshot
  factory ChatUser.fromFirestore(Map<String, dynamic> data) {
    return ChatUser(
      uid: data['uid'] ?? '',
      name: data['name'] ?? 'Unknown User',
      lastMessage: data['lastMessage'] ?? 'No messages yet',
      time: data['time'] ?? '',
      isOnline: data['isOnline'] ?? false,
      avatarUrl: data['avatarUrl'] ?? 'https://i.pravatar.cc/150',
      unreadCount: data['unreadCount'] ?? 0,
    );
  }
  
  // Method to create a copy of the user with an updated unreadCount
  ChatUser copyWith({
    String? lastMessage,
    String? time,
    int? unreadCount,
  }) {
    return ChatUser(
      uid: uid,
      name: name,
      isOnline: isOnline,
      avatarUrl: avatarUrl,
      lastMessage: lastMessage ?? this.lastMessage,
      time: time ?? this.time,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

// Mock Stream (Updated with unreadCount and now a StreamController for dynamic updates)
// We will use a simple, mock stream that yields data once for simplicity.
Stream<List<ChatUser>> getChatUsersStream() async* {
  // Simulating fetching data with a small delay
  await Future.delayed(const Duration(milliseconds: 500));

  List<ChatUser> users = [
    // Unread count: 2
    ChatUser(uid: 'u1', name: 'Aditi Sharma', lastMessage: 'Let\'s meet this evening?', time: '10:45 AM', isOnline: true, unreadCount: 2),
    // Unread count: 0
    ChatUser(uid: 'u2', name: 'Rahul Verma', lastMessage: 'Okay, I will send it tomorrow.', time: 'Yesterday', isOnline: false, unreadCount: 0),
    // Unread count: 1
    ChatUser(uid: 'u3', name: 'Priya Singh', lastMessage: 'Watched the new Flutter video?', time: '9:30 AM', isOnline: true, unreadCount: 1),
    // Unread count: 0
    ChatUser(uid: 'u4', name: 'Gaurav K.', lastMessage: 'Hello there!', time: '11:00 AM', isOnline: false, unreadCount: 0),
    // Unread count: 5 (High count for testing)
    ChatUser(uid: 'u5', name: 'Neha Gupta', lastMessage: 'Sure, send it over.', time: '8:00 PM', isOnline: true, unreadCount: 5),
  ];

  yield users;
}

// ------------------------------------------------------------------
// Main App Widget for running the example
// ------------------------------------------------------------------

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Using a more vibrant primary color like Indigo or Deep Purple for a modern feel
    const primaryColor = Color(0xFF5C6BC0); // Indigo 300

    return MaterialApp(
      title: 'Aesthetic Chat App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: primaryColor,
        primarySwatch: Colors.indigo, // For full color palette
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          color: primaryColor,
          iconTheme: IconThemeData(color: Colors.white),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: primaryColor,
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const HomePage(),
    );
  }
}


// ------------------------------------------------------------------
// Home Page Widget (Aesthetic List View)
// ------------------------------------------------------------------

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Store the chat users to enable updating the last message and unread count
  List<ChatUser> _chatUsers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  void _fetchUsers() async {
    final initialUsers = await getChatUsersStream().first;
    setState(() {
      _chatUsers = initialUsers;
      _isLoading = false;
    });
  }

  // Function to update the last message and reset unread count after opening chat
  void _openChatScreen(BuildContext context, ChatUser user) async {
    // Navigate and wait for the ChatScreen to pop
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          peerUser: user,
          currentUserName: 'Your Name', // Placeholder for the logged-in user
        ),
      ),
    );

    // After returning from the chat screen (the user has closed it)
    if (result != null && result is String) {
      final String lastMessage = result;
      final String currentTime = TimeOfDay.now().format(context); // Simple time update

      setState(() {
        // Find the user and update their data
        int userIndex = _chatUsers.indexWhere((u) => u.uid == user.uid);
        if (userIndex != -1) {
          _chatUsers[userIndex] = _chatUsers[userIndex].copyWith(
            lastMessage: 'You: $lastMessage', // Indicate the current user sent the last message
            time: currentTime,
            unreadCount: 0, // Reset unread count
          );
          // Optional: Move the updated user to the top of the list
          final updatedUser = _chatUsers.removeAt(userIndex);
          _chatUsers.insert(0, updatedUser);
        }
      });
    } else {
      // If the chat screen was opened and closed, just reset the unread count
      setState(() {
         int userIndex = _chatUsers.indexWhere((u) => u.uid == user.uid);
         if (userIndex != -1) {
            _chatUsers[userIndex] = _chatUsers[userIndex].copyWith(
              unreadCount: 0, // Reset unread count
            );
         }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Chats',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 32, color: Colors.white), // Set color to white for contrast
        ),
        toolbarHeight: 80, // Taller app bar
        elevation: 4,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white, size: 28),
            onPressed: () {
              // Settings action
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Aesthetic Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search chats...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF5C6BC0)), // Primary color hint
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: const Color(0xFFECEFF1), // Light blue-grey background
                contentPadding: const EdgeInsets.symmetric(vertical: 10.0),
              ),
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C6BC0)))
                : _chatUsers.isEmpty
                    ? const Center(child: Text('No chats found. Start a new conversation!'))
                    : ListView.builder(
                        itemCount: _chatUsers.length,
                        itemBuilder: (context, index) {
                          final user = _chatUsers[index];

                          // Staggered entry animation with slight vertical bounce
                          return TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.0, end: 1.0),
                            duration: Duration(milliseconds: 400 + (index * 70)), // Slower, more pronounced stagger
                            curve: Curves.easeOutCubic,
                            builder: (context, value, child) {
                              return Transform.translate(
                                // Slide-in effect
                                offset: Offset(50 * (1 - value), 0),
                                child: Opacity(
                                  opacity: value,
                                  child: child,
                                ),
                              );
                            },
                            child: _buildChatListItem(context, user, () => _openChatScreen(context, user)),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // New chat action
        },
        child: const Icon(Icons.message, color: Colors.white),
      ),
    );
  }

  // ------------------------------------------------------------------
  // Chat List Item (Aesthetic with Unread Count Badge)
  // ------------------------------------------------------------------
  Widget _buildChatListItem(BuildContext context, ChatUser user, VoidCallback onTap) {
    final bool hasUnread = user.unreadCount > 0;
    // Highlight the name and message if there are unread messages
    final FontWeight nameWeight = hasUnread ? FontWeight.w800 : FontWeight.bold;
    final FontWeight messageWeight = hasUnread ? FontWeight.w600 : FontWeight.normal;
    final Color primaryColor = Theme.of(context).primaryColor;

    return InkWell(
      onTap: onTap,
      splashColor: primaryColor.withOpacity(0.1), // Gentle splash color
      highlightColor: primaryColor.withOpacity(0.05), // Subtle tap highlight
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            // Profile Picture with Online/Offline Status Indicator
            Stack(
              children: [
                CircleAvatar(
                  radius: 30, // Slightly larger avatar
                  backgroundImage: NetworkImage(user.avatarUrl),
                  backgroundColor: primaryColor.withOpacity(0.1),
                ),
                // Online Status Badge
                if (user.isOnline)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 14, // Larger online dot
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.greenAccent.shade400,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3), // Thicker border for prominence
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(width: 15),

            // Name and Last Message
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: TextStyle(
                      fontWeight: nameWeight,
                      fontSize: 18,
                      color: hasUnread ? Colors.black : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.lastMessage,
                    style: TextStyle(
                      color: hasUnread ? Colors.black : Colors.grey.shade600,
                      fontSize: 14,
                      fontWeight: messageWeight,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Time and Unread Count Badge
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Time
                Text(
                  user.time,
                  style: TextStyle(
                    fontSize: 13,
                    color: hasUnread ? primaryColor : Colors.grey.shade500, // Primary color for unread time
                    fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 8),

                // Unread Badge with Animation
                if (hasUnread)
                  AnimatedContainer( // Use AnimatedContainer for subtle size/color change effect
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: primaryColor, // Consistent highlight color
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withOpacity(0.4),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ],
                    ),
                    child: Text(
                      user.unreadCount > 99 ? '99+' : user.unreadCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------
// Chat Screen Widget (Aesthetic Message Bubbles and Animation)
// ------------------------------------------------------------------

class ChatScreen extends StatefulWidget {
  final ChatUser peerUser;
  final String currentUserName;

  const ChatScreen({
    super.key,
    required this.peerUser,
    required this.currentUserName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  // A simple list to hold messages (with a mock 'sender' indicator)
  // For the mock messages, true means current user, false means peer user
  final List<Map<String, dynamic>> _messages = [
    {'text': 'That\'s a great idea! Aesthetic apps always get better user engagement.', 'isCurrentUser': false}, // Peer message
    {'text': 'Yes, and I\'m working on making the UI more aesthetic with animations and better colors.', 'isCurrentUser': true}, // Current user message
    {'text': 'Looks good! Did you add the ChatScreen yet?', 'isCurrentUser': false}, // Peer message
    {'text': 'I\'m doing great, thanks! Just finishing up the Flutter chat UI.', 'isCurrentUser': true}, // Current user message
    {'text': 'Hey, how are you?', 'isCurrentUser': false}, // Peer message
  ];

  // Animation controller for the 'pop-in' effect of new messages
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    // Initialize the animation controller (will be used when a *new* message is sent)
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleSubmitted(String text) {
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) return;

    // Reset and start the animation for the new message
    _animationController.reset();
    _animationController.forward();

    setState(() {
      _messages.insert(0, {'text': trimmedText, 'isCurrentUser': true}); // Add new message to the top (since reverse is true)
    });
    
    _textController.clear();
    
    // Scroll to the newest message (which is at index 0 due to reverse: true)
    _scrollController.animateTo(
      0.0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );

    // Pass the last message back to the HomePage when the screen is popped
    // This is done implicitly by the Navigator.pop call in the AppBar's leading button.
    // However, to pass the *new* message, we need to ensure the most recent message is returned on pop.
  }

  // Override the back button press to ensure we return the last message
  Future<bool> _onWillPop() async {
    final lastMessage = _messages.isNotEmpty ? _messages.first['text'] : null;
    Navigator.pop(context, lastMessage);
    return false; // Prevent the default back button behavior
  }


  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Prevent default pop
      onPopInvoked: (didPop) async {
        if (!didPop) {
          await _onWillPop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => _onWillPop(), // Use custom pop logic
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.peerUser.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
              ),
              Text(
                widget.peerUser.isOnline ? 'Online' : 'Last seen ${widget.peerUser.time}',
                style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.8)),
              ),
            ],
          ),
          actions: [
            CircleAvatar(
              radius: 20,
              backgroundImage: NetworkImage(widget.peerUser.avatarUrl),
            ),
            const SizedBox(width: 15),
          ],
          elevation: 0,
        ),
        body: Column(
          children: <Widget>[
            // Message List Area
            Expanded(
              child: Container(
                color: Colors.grey.shade50, // Subtle background color for chat area
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(12.0),
                  reverse: true, // New messages appear at the bottom
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final messageData = _messages[index];
                    final message = messageData['text'] as String;
                    final isCurrentUser = messageData['isCurrentUser'] as bool;
                    
                    // Only apply the animation to the *newest* message (index 0)
                    if (index == 0 && isCurrentUser) {
                      return _buildAnimatedMessageBubble(message, isCurrentUser, _animationController);
                    }
                    
                    return _buildMessageBubble(message, isCurrentUser);
                  },
                ),
              ),
            ),
            // Input Area
            _buildTextComposer(),
          ],
        ),
      ),
    );
  }
  
  // Widget for an animated single message bubble (for new messages)
  Widget _buildAnimatedMessageBubble(String message, bool isCurrentUser, AnimationController controller) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: controller, curve: Curves.easeIn),
      child: ScaleTransition(
        // Scale in from slightly smaller size (0.9 to 1.0)
        scale: Tween<double>(begin: 0.9, end: 1.0).animate(
          CurvedAnimation(
            parent: controller,
            curve: Curves.easeOutBack,
          ),
        ),
        child: _buildMessageBubble(message, isCurrentUser),
      ),
    );
  }

  // Widget for a single message bubble (Aesthetic design)
  Widget _buildMessageBubble(String message, bool isCurrentUser) {
    final Color primaryColor = Theme.of(context).primaryColor;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: isCurrentUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: <Widget>[
          // Optional: Add avatar for the peer user on the left
          if (!isCurrentUser)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: CircleAvatar(
                radius: 15,
                backgroundImage: NetworkImage(widget.peerUser.avatarUrl),
              ),
            ),
          
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75), // Wider limit
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              // Gradient for the current user's message
              gradient: isCurrentUser
                  ? LinearGradient(
                      colors: [primaryColor, primaryColor.shade500()],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: isCurrentUser ? null : Colors.white, // White background for peer
              
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: isCurrentUser ? const Radius.circular(20) : const Radius.circular(4), // Pointed corner for peer
                bottomRight: isCurrentUser ? const Radius.circular(4) : const Radius.circular(20), // Pointed corner for current user
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              message,
              style: TextStyle(
                color: isCurrentUser ? Colors.white : Colors.black87,
                fontSize: 15,
              ),
            ),
          ),
          
          // Optional: Add a checkmark/sent indicator for current user messages
          if (isCurrentUser)
            Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 20.0),
              child: Icon(Icons.done_all, color: primaryColor.shade500(), size: 16),
            ),
        ],
      ),
    );
  }
  
  // Widget for the text input field (Refined look)
  Widget _buildTextComposer() {
    final Color primaryColor = Theme.of(context).primaryColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1.0)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.attach_file, color: Colors.grey),
          const SizedBox(width: 8),
          Flexible(
            child: TextField(
              controller: _textController,
              onSubmitted: _handleSubmitted,
              decoration: InputDecoration.collapsed(
                hintText: 'Type a message...',
                hintStyle: TextStyle(color: Colors.grey.shade500),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 4.0),
            child: CircleAvatar(
              backgroundColor: primaryColor,
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white, size: 24),
                onPressed: () => _handleSubmitted(_textController.text),
                padding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Extension to allow simple access to primary color shades in the ChatScreen
extension ColorShades on Color {
  Color shade500() => withOpacity(0.7); // Adjusted opacity for a more visible shade
  Color shade300() => withOpacity(0.5); // Adjusted opacity for a more visible shade
}