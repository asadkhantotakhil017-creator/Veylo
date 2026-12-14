
import 'package:flutter/material.dart';

void main() {
  runApp(const VeyloApp());
}

class VeyloApp extends StatelessWidget {
  const VeyloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VEYLO',
      theme: ThemeData.dark(),
      home: const WelcomePage(),
    );
  }
}

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  Color accent = const Color(0xFF2878FF);
  bool useEmail = true;

  final email = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();

  final colors = [
    const Color(0xFF2878FF),
    Colors.purple,
    Colors.green,
    Colors.pink,
    Colors.orange,
    Colors.red,
    Colors.cyan,
    Colors.white,
  ];

  @override
  void dispose() {
    email.dispose();
    phone.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080808),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 35),
                Icon(
                  Icons.forum_rounded,
                  size: 75,
                  color: accent,
                ),
                const SizedBox(height: 12),
                Text(
                  'VEYLO',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 7,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'CONNECT THE WORLD',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white54,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 50),
                const Text(
                  'Welcome to Veylo',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Create your account and connect with friends.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54),
                ),
                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      child: _tab('Email', useEmail, () {
                        setState(() => useEmail = true);
                      }),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _tab('Phone', !useEmail, () {
                        setState(() => useEmail = false);
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                _field(
                  useEmail ? 'Email address' : 'Phone number',
                  useEmail ? Icons.email_outlined : Icons.phone_outlined,
                  useEmail ? email : phone,
                ),
                const SizedBox(height: 15),
                _field(
                  'Password',
                  Icons.lock_outline,
                  password,
                  secret: true,
                ),
                const SizedBox(height: 25),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(17),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Welcome! Account service will be connected soon.',
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    'CREATE ACCOUNT',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 35),
                const Text(
                  'CUSTOMIZE YOUR COLORS',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 18),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 15,
                  runSpacing: 15,
                  children: colors.map((color) {
                    return GestureDetector(
                      onTap: () {
                        setState(() => accent = color);
                      },
                      child: CircleAvatar(
                        radius: 19,
                        backgroundColor: color,
                        child: accent == color
                            ? const Icon(
                                Icons.check,
                                color: Colors.black,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 35),
                const Text(
                  'Already have an account? Log in',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(String title, bool selected, VoidCallback action) {
    return GestureDetector(
      onTap: action,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? accent : const Color(0xFF202020),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _field(
    String label,
    IconData icon,
    TextEditingController controller, {
    bool secret = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: secret,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: accent),
        hintText: label,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: const Color(0xFF1B1B1B),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
