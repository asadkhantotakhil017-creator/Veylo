
import 'package:flutter/material.dart';

void main() => runApp(const VeyloNewApp());

class VeyloNewApp extends StatefulWidget {
  const VeyloNewApp({super.key});

  @override
  State<VeyloNewApp> createState() => _VeyloNewAppState();
}

class _VeyloNewAppState extends State<VeyloNewApp> {
  Color accent = const Color(0xFF2878FF);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VEYLO',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF080808),
        colorScheme: ColorScheme.dark(primary: accent),
      ),
      home: LoginPage(
        accent: accent,
        changeColor: (c) => setState(() => accent = c),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  final Color accent;
  final Function(Color) changeColor;

  const LoginPage({
    super.key,
    required this.accent,
    required this.changeColor,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool register = false;
  bool hidePassword = true;

  void enterApp() {
    if (email.text.trim().isEmpty ||
        password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter email and password')),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomePage(
          email: email.text.trim(),
          accent: widget.accent,
          changeColor: widget.changeColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(26),
            child: Column(
              children: [
                Icon(Icons.forum_rounded,
                    size: 85, color: widget.accent),
                const SizedBox(height: 10),
                Text('VEYLO',
                    style: TextStyle(
                      fontSize: 39,
                      letterSpacing: 8,
                      fontWeight: FontWeight.bold,
                      color: widget.accent,
                    )),
                const Text('CONNECT THE WORLD',
                    style: TextStyle(color: Colors.white54)),
                const SizedBox(height: 45),
                Text(
                  register ? 'Create Account' : 'Welcome Back',
                  style: const TextStyle(
                      fontSize: 27, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 25),
                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.email),
                    hintText: 'Email address',
                    filled: true,
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: password,
                  obscureText: hidePassword,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock),
                    hintText: 'Password',
                    filled: true,
                    suffixIcon: IconButton(
                      icon: Icon(hidePassword
                          ? Icons.visibility
                          : Icons.visibility_off),
                      onPressed: () => setState(
                          () => hidePassword = !hidePassword),
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 53,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.accent,
                    ),
                    onPressed: enterApp,
                    child: Text(register
                        ? 'CREATE ACCOUNT'
                        : 'LOGIN'),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(
                      () => register = !register),
                  child: Text(register
                      ? 'Already have an account? Login'
                      : 'Create a new account'),
                ),
                const SizedBox(height: 25),
                const Text('CUSTOMIZE YOUR COLORS'),
                const SizedBox(height: 15),
                Wrap(
                  spacing: 15,
                  children: [
                    Colors.blue,
                    Colors.purple,
                    Colors.green,
                    Colors.pink,
                    Colors.orange,
                    Colors.red,
                    Colors.cyan,
                    Colors.white,
                  ].map((c) => GestureDetector(
                    onTap: () => widget.changeColor(c),
                    child: CircleAvatar(
                      backgroundColor: c,
                      radius: 17,
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Veylo communication platform',
                  style: TextStyle(color: Colors.white38),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final String email;
  final Color accent;
  final Function(Color) changeColor;

  const HomePage({
    super.key,
    required this.email,
    required this.accent,
    required this.changeColor,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int page = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const ChatsPage(),
      const CallsPage(),
      const ContactsPage(),
      SettingsPage(
        email: widget.email,
        accent: widget.accent,
        changeColor: widget.changeColor,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF101010),
        title: Text('VEYLO',
            style: TextStyle(
                color: widget.accent,
                letterSpacing: 4,
                fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(
                    content: Text('Search service needs setup'))),
          ),
        ],
      ),
      body: pages[page],
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF151515),
        selectedIndex: page,
        onDestinationSelected: (i) => setState(() => page = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.chat), label: 'Chats'),
          NavigationDestination(
              icon: Icon(Icons.call), label: 'Calls'),
          NavigationDestination(
              icon: Icon(Icons.people), label: 'Contacts'),
          NavigationDestination(
              icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

class ChatsPage extends StatelessWidget {
  const ChatsPage({super.key});

  final List<Map<String, dynamic>> people = const [
    {'name': 'Ahmad', 'message': 'Hello! How are you?', 'icon': 'A'},
    {'name': 'Mohammad', 'message': 'Voice message', 'icon': 'M'},
    {'name': 'Ali', 'message': 'See you soon!', 'icon': 'A'},
    {'name': 'Friends Group', 'message': 'Welcome to Veylo', 'icon': 'G'},
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const Padding(
          padding: EdgeInsets.all(18),
          child: Text('Your Messages',
              style: TextStyle(fontSize: 23,
                  fontWeight: FontWeight.bold)),
        ),
        ...people.map((p) => ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.blue,
            child: Text(p['icon']),
          ),
          title: Text(p['name']),
          subtitle: Text(p['message']),
          trailing: const Icon(Icons.arrow_forward_ios, size: 15),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatRoom(name: p['name']),
            ),
          ),
        )),
      ],
    );
  }
}

class ChatRoom extends StatefulWidget {
  final String name;
  const ChatRoom({super.key, required this.name});

  @override
  State<ChatRoom> createState() => _ChatRoomState();
}

class _ChatRoomState extends State<ChatRoom> {
  final controller = TextEditingController();
  final messages = <String>[];

  void send() {
    if (controller.text.trim().isEmpty) return;
    setState(() {
      messages.add(controller.text.trim());
      controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.call),
            onPressed: () => notice(context, 'Voice calling needs setup'),
          ),
          IconButton(
            icon: const Icon(Icons.videocam),
            onPressed: () => notice(context, 'Video calling needs setup'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(15),
              children: messages.map((m) => Align(
                alignment: Alignment.centerRight,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(m),
                ),
              )).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.attach_file),
                  onPressed: () => notice(context, 'File sharing needs setup'),
                ),
                IconButton(
                  icon: const Icon(Icons.mic),
                  onPressed: () => notice(context, 'Voice messages need setup'),
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      hintText: 'Write a message...',
                      filled: true,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.blue),
                  onPressed: send,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CallsPage extends StatelessWidget {
  const CallsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.call, size: 65, color: Colors.blue),
          const SizedBox(height: 15),
          const Text('Calls',
              style: TextStyle(fontSize: 25)),
          const SizedBox(height: 10),
          const Text('Your call history will appear here.',
              style: TextStyle(color: Colors.white54)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => notice(
                context, 'Calling service needs server setup'),
            icon: const Icon(Icons.add_call),
            label: const Text('New Call'),
          ),
        ],
      ),
    );
  }
}

class ContactsPage extends StatelessWidget {
  const ContactsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people, size: 65, color: Colors.blue),
          SizedBox(height: 15),
          Text('Contacts', style: TextStyle(fontSize: 25)),
          Text('Your friends will appear here.',
              style: TextStyle(color: Colors.white54)),
        ],
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  final String email;
  final Color accent;
  final Function(Color) changeColor;

  const SettingsPage({
    super.key,
    required this.email,
    required this.accent,
    required this.changeColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const CircleAvatar(
          radius: 42,
          child: Icon(Icons.person, size: 45),
        ),
        const SizedBox(height: 15),
        Center(child: Text(email)),
        const Divider(height: 35),
        const Text('Appearance',
            style: TextStyle(fontSize: 20)),
        Wrap(
          spacing: 15,
          children: [
            Colors.blue,
            Colors.purple,
            Colors.green,
            Colors.pink,
            Colors.orange,
            Colors.red,
            Colors.cyan,
            Colors.white,
          ].map((c) => GestureDetector(
            onTap: () => changeColor(c),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: c,
            ),
          )).toList(),
        ),
        const SizedBox(height: 25),
        const ListTile(
          leading: Icon(Icons.security),
          title: Text('Privacy and Security'),
        ),
        const ListTile(
          leading: Icon(Icons.notifications),
          title: Text('Notifications'),
        ),
        const ListTile(
          leading: Icon(Icons.help),
          title: Text('Help and Support'),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
          ),
          onPressed: () => Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => LoginPage(
                accent: accent,
                changeColor: changeColor,
              ),
            ),
            (route) => false,
          ),
          icon: const Icon(Icons.logout),
          label: const Text('LOG OUT'),
        ),
      ],
    );
  }
}

void notice(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}
