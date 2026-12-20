import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

final auth = FirebaseAuth.instance;
final db = FirebaseFirestore.instance;

const purple = Color(0xFF7654F6);
const background = Color(0xFF101018);
const cardColor = Color(0xFF242432);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const VeyloApp());
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}

class VeyloApp extends StatelessWidget {
  const VeyloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VEYLO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          brightness: Brightness.dark,
          surface: cardColor,
        ),
        useMaterial3: true,
        visualDensity: VisualDensity.standard,
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: Colors.white,
          centerTitle: false,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        cardTheme: CardThemeData(
          color: cardColor,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: purple,
            foregroundColor: Colors.white,
            disabledBackgroundColor: purple.withValues(alpha: 0.35),
            disabledForegroundColor: Colors.white70,
            minimumSize: const Size.fromHeight(52),
            elevation: 0,
            textStyle: const TextStyle(
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFFB9A9FF),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: cardColor,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 17,
          ),
          labelStyle: const TextStyle(color: Color(0xFFB9B9CA)),
          prefixIconColor: const Color(0xFFB9A9FF),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: purple, width: 1.6),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: const Color(0xFF302B43),
          contentTextStyle: const TextStyle(color: Colors.white),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        dividerTheme: DividerThemeData(
          color: Colors.white.withValues(alpha: 0.07),
          thickness: 1,
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: auth.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingPage();
        }

        if (snapshot.data == null) {
          return const LoginPage();
        }

        return const HomePage();
      },
    );
  }
}

class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

// ---------------- LOGIN AND REGISTER ----------------

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final username = TextEditingController();

  bool isRegister = false;
  bool loading = false;
  bool hidePassword = true;

  Future<void> submit() async {
    final e = email.text.trim();
    final p = password.text.trim();
    final name = username.text.trim();

    if (e.isEmpty || p.isEmpty) {
      showMessage(context, 'Enter email and password.');
      return;
    }

    if (isRegister && name.isEmpty) {
      showMessage(context, 'Enter your username.');
      return;
    }

    if (p.length < 6) {
      showMessage(context, 'Password must be at least 6 characters.');
      return;
    }

    setState(() => loading = true);

    try {
      if (isRegister) {
        final result = await auth.createUserWithEmailAndPassword(
          email: e,
          password: p,
        );

        final user = result.user!;

        await db.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'username': name,
          'online': true,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        final result = await auth.signInWithEmailAndPassword(
          email: e,
          password: p,
        );

        final user = result.user!;
        final ref = db.collection('users').doc(user.uid);
        final doc = await ref.get();

        if (!doc.exists) {
          await ref.set({
            'uid': user.uid,
            'username': 'User',
            'online': true,
            'createdAt': FieldValue.serverTimestamp(),
          });
        } else {
          await ref.set({
            'online': true,
          }, SetOptions(merge: true));
        }
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        showMessage(context, error.message ?? 'Login failed.');
      }
    } catch (error) {
      if (mounted) {
        showMessage(context, 'Error: $error');
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> resetPassword() async {
    final e = email.text.trim();

    if (e.isEmpty) {
      showMessage(context, 'Enter your email first.');
      return;
    }

    try {
      await auth.sendPasswordResetEmail(email: e);
      if (mounted) {
        showMessage(context, 'Password reset email sent.');
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        showMessage(context, error.message ?? 'Could not send email.');
      }
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    username.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(
                Icons.forum_rounded,
                size: 85,
                color: purple,
              ),
              const SizedBox(height: 15),
              const Text(
                'VEYLO',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 6,
                ),
              ),
              const SizedBox(height: 8),
              Text(isRegister ? 'Create your account' : 'Welcome back'),
              const SizedBox(height: 30),

              if (isRegister) ...[
                TextField(
                  controller: username,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 15),
              ],

              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 15),

              TextField(
                controller: password,
                obscureText: hidePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() => hidePassword = !hidePassword);
                    },
                    icon: Icon(
                      hidePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: loading ? null : submit,
                  child: loading
                      ? const CircularProgressIndicator()
                      : Text(isRegister ? 'CREATE ACCOUNT' : 'LOGIN'),
                ),
              ),

              if (!isRegister)
                TextButton(
                  onPressed: resetPassword,
                  child: const Text('Forgot Password?'),
                ),

              TextButton(
                onPressed: loading
                    ? null
                    : () => setState(() => isRegister = !isRegister),
                child: Text(
                  isRegister
                      ? 'Already have an account? Login'
                      : 'Create a new account',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- HOME PAGE ----------------

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final search = TextEditingController();
  StreamSubscription? incomingCallsSubscription;
  final Set<String> shownIncomingCalls = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _setOnline(true);
    final myId = auth.currentUser!.uid;
    incomingCallsSubscription = db.collection('calls')
        .where('calleeId', isEqualTo: myId)
        .where('status', isEqualTo: 'ringing')
        .snapshots()
        .listen((snapshot) {
      for (final change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added &&
            shownIncomingCalls.add(change.doc.id)) {
          _showIncomingCall(change.doc);
        }
      }
    });
  }

  Future<void> _setOnline(bool value) async {
    final user = auth.currentUser;
    if (user == null) return;
    try {
      await db.collection('users').doc(user.uid).set({
        'online': value,
        'lastSeen': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)).timeout(const Duration(seconds: 3));
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _setOnline(true);
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _setOnline(false);
    }
  }

  Future<void> _showIncomingCall(
      DocumentSnapshot<Map<String, dynamic>> callDoc) async {
    if (!mounted) return;
    final data = callDoc.data() ?? <String, dynamic>{};
    final callerName = (data['callerName'] ?? 'User').toString();
    final video = data['video'] == true;
    final accepted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(video ? 'Incoming video call' : 'Incoming voice call'),
        content: Text('$callerName is calling you.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Reject'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Accept'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (accepted == true) {
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => CallPage(
          peerId: (data['callerId'] ?? '').toString(),
          peerName: callerName,
          video: video,
          incomingCallId: callDoc.id,
        ),
      ));
    } else {
      await callDoc.reference.set({
        'status': 'rejected',
        'endedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  Future<void> logout() async {
    try {
      final user = auth.currentUser;
      if (user != null) {
        try {
          await db.collection('users').doc(user.uid).set({
            'online': false,
          }, SetOptions(merge: true)).timeout(const Duration(seconds: 2));
        } catch (_) {
          // Sign out must still work if the offline-status update fails.
        }
      }
      await auth.signOut();
    } catch (error) {
      if (mounted) showMessage(context, 'Logout failed: $error');
    }
  }

  Future<void> editProfile() async {
    final user = auth.currentUser;
    if (user == null) return;

    final ref = db.collection('users').doc(user.uid);
    final doc = await ref.get();

    final controller = TextEditingController(
      text: doc.data()?['username']?.toString() ?? '',
    );

    if (!mounted) {
      controller.dispose();
      return;
    }

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Username'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'New username',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = controller.text.trim();

                if (name.isEmpty) {
                  showMessage(context, 'Username cannot be empty.');
                  return;
                }

                try {
                  await ref.set({
                    'username': name,
                  }, SetOptions(merge: true));

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }
                } catch (error) {
                  if (mounted) {
                    showMessage(context, 'Update failed: $error');
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    incomingCallsSubscription?.cancel();
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final me = auth.currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'VEYLO',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 4,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Create group',
            icon: const Icon(Icons.group_add_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateGroupPage()),
              );
            },
          ),
          IconButton(
            tooltip: 'Phone number verification',
            icon: const Icon(Icons.phone_android),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PhoneNumberPage()),
            ),
          ),
          IconButton(
            onPressed: editProfile,
            icon: const Icon(Icons.person_outline),
            tooltip: 'Edit profile',
          ),
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: TextField(
              controller: search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search people...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: () {
                    search.clear();
                    setState(() {});
                  },
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: db.collection('users').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Could not load users.'),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final users = snapshot.data!.docs.where((doc) {
                  if (doc.id == me.uid) return false;

                  final name = (doc.data()['username'] ?? '')
                      .toString()
                      .toLowerCase();

                  return name.contains(search.text.toLowerCase());
                }).toList();

                if (users.isEmpty) {
                  return const Center(
                    child: Text('No users found.'),
                  );
                }

                return ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    final data = user.data();
                    final name = (data['username'] ?? 'User').toString();
                    final online = data['online'] == true;

                    return Card(
                      color: cardColor,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: purple,
                          child: Text(
                            name.isEmpty ? '?' : name[0].toUpperCase(),
                          ),
                        ),
                        title: Text(name),
                        subtitle: Row(
                          children: [
                            Icon(
                              Icons.circle,
                              size: 9,
                              color: online ? Colors.green : Colors.grey,
                            ),
                            const SizedBox(width: 6),
                            Text(online ? 'Online' : 'Offline'),
                          ],
                        ),
                        trailing: const Icon(
                          Icons.chat_bubble_outline,
                          color: purple,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatPage(
                                receiverId: user.id,
                                receiverName: name,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


// ---------------- VERIFIED PHONE NUMBER ----------------

class PhoneNumberPage extends StatefulWidget {
  const PhoneNumberPage({super.key});

  @override
  State<PhoneNumberPage> createState() => _PhoneNumberPageState();
}

class _PhoneNumberPageState extends State<PhoneNumberPage> {
  final phoneController = TextEditingController();
  final codeController = TextEditingController();
  String? verificationId;
  bool sending = false;
  bool linking = false;
  String message = 'Enter your number with country code, for example +93...';

  Future<void> sendCode() async {
    final phone = phoneController.text.trim();
    if (!phone.startsWith('+') || phone.length < 8) {
      showMessage(context, 'Use international format, for example +937...');
      return;
    }
    setState(() {
      sending = true;
      message = 'Sending verification code...';
    });
    try {
      await auth.verifyPhoneNumber(
        phoneNumber: phone,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (credential) async {
          await _linkPhone(credential);
        },
        verificationFailed: (error) {
          if (mounted) {
            setState(() {
              sending = false;
              message = error.message ?? 'Phone verification failed.';
            });
          }
        },
        codeSent: (id, token) {
          if (!mounted) return;
          setState(() {
            verificationId = id;
            sending = false;
            message = 'SMS code sent. Enter the 6-digit code.';
          });
        },
        codeAutoRetrievalTimeout: (id) {
          verificationId = id;
        },
      );
    } catch (error) {
      if (mounted) setState(() {
        sending = false;
        message = 'Could not send code: $error';
      });
    }
  }

  Future<void> confirmCode() async {
    final id = verificationId;
    final code = codeController.text.trim();
    if (id == null || code.length < 6) {
      showMessage(context, 'Enter the SMS verification code.');
      return;
    }
    final credential = PhoneAuthProvider.credential(
      verificationId: id,
      smsCode: code,
    );
    await _linkPhone(credential);
  }

  Future<void> _linkPhone(PhoneAuthCredential credential) async {
    if (linking) return;
    setState(() => linking = true);
    try {
      final user = auth.currentUser;
      if (user == null) throw Exception('Please sign in again.');
      final result = await user.linkWithCredential(credential);
      final phone = result.user?.phoneNumber;
      if (phone == null) throw Exception('Verified number was not returned.');
      await db.collection('privateUsers').doc(user.uid).set({
        'phoneNumber': phone,
        'phoneVerified': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      if (mounted) {
        setState(() {
          message = 'Your phone number has been verified successfully.';
          verificationId = null;
          codeController.clear();
        });
        showMessage(context, 'Phone number verified.');
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() {
        message = error.message ?? 'Could not link this phone number.';
      });
    } catch (error) {
      if (mounted) setState(() => message = '$error');
    } finally {
      if (mounted) setState(() => linking = false);
    }
  }

  @override
  void dispose() {
    phoneController.dispose();
    codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify phone number')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.verified_user_outlined, size: 64, color: purple),
          const SizedBox(height: 18),
          const Text(
            'Link a verified mobile number to your VEYLO account. '
            'Your number is stored privately and is not shown in public profiles.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone number (+country code)',
              prefixIcon: Icon(Icons.phone),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: sending || linking ? null : sendCode,
              child: Text(sending ? 'Sending...' : 'Send SMS code'),
            ),
          ),
          if (verificationId != null) ...[
            const SizedBox(height: 18),
            TextField(
              controller: codeController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: '6-digit SMS code',
                prefixIcon: Icon(Icons.sms_outlined),
              ),
            ),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: linking ? null : confirmCode,
                child: Text(linking ? 'Verifying...' : 'Verify number'),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ---------------- PRIVATE CHAT ----------------

class ChatPage extends StatefulWidget {
  final String receiverId;
  final String receiverName;

  const ChatPage({
    super.key,
    required this.receiverId,
    required this.receiverName,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final messageController = TextEditingController();

  bool sending = false;
  bool chatReady = false;
  String? chatError;

  String get myId => auth.currentUser!.uid;

  List<String> get members {
    final ids = [myId, widget.receiverId]..sort();
    return ids;
  }

  String get chatId => '${members[0]}_${members[1]}';

  @override
  void initState() {
    super.initState();
    prepareChat();
  }

  Future<void> prepareChat() async {
    final chat = db.collection('chats').doc(chatId);

    // Create/confirm the parent chat document before starting the messages
    // listener. Firestore rejects reads from /messages when the parent chat
    // does not yet exist or the current user is not in its members list.
    final write = chat.set({
      'members': members,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Keep the offline-first behavior: when offline, the write stays queued
    // locally. The timeout only releases the UI; it does not cancel the write.
    try {
      await write.timeout(const Duration(seconds: 4));
      if (mounted) {
        setState(() {
          chatReady = true;
          chatError = null;
        });
      }
    } on TimeoutException {
      if (mounted) {
        setState(() {
          chatReady = true;
          chatError = null;
        });
      }
      write.then<void>((_) {}, onError: (Object error) {
        if (mounted) showMessage(context, 'Chat sync failed: $error');
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          chatReady = false;
          chatError = error.toString();
        });
        showMessage(context, 'Could not open chat: $error');
      }
    }
  }

  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    final me = auth.currentUser;

    if (text.isEmpty || sending || !chatReady || me == null) return;

    setState(() => sending = true);

    // Read only from the local Firestore cache. A network read here would
    // block sending when the phone has no internet connection.
    var myName = 'User';
    try {
      final userDoc = await db.collection('users').doc(me.uid)
          .get(const GetOptions(source: Source.cache));
      myName = (userDoc.data()?['username'] ?? 'User').toString();
    } catch (_) {}

    final chat = db.collection('chats').doc(chatId);
    final messageRef = chat.collection('messages').doc();
    final now = Timestamp.now();

    // Firestore Android persistence stores these writes locally and syncs
    // them automatically when connectivity returns. Keep a local timestamp
    // so the message appears immediately in the ordered message stream.
    final messageWrite = messageRef.set({
      'text': text,
      'senderId': me.uid,
      'senderName': myName,
      'receiverId': widget.receiverId,
      'createdAt': now,
      'serverCreatedAt': FieldValue.serverTimestamp(),
    });
    messageWrite.then<void>((_) {}, onError: (Object error) {
      if (mounted) showMessage(context, 'Message could not sync: $error');
    });

    final chatWrite = chat.set({
      'members': members,
      'lastMessage': text,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    chatWrite.then<void>((_) {}, onError: (Object error) {
      if (mounted) showMessage(context, 'Chat could not sync: $error');
    });

    messageController.clear();
    if (mounted) setState(() => sending = false);
  }

  String formatTime(dynamic timestamp) {
    if (timestamp is! Timestamp) return '';

    final date = timestamp.toDate().toLocal();
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Voice call',
            icon: const Icon(Icons.call),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CallPage(
                  peerId: widget.receiverId,
                  peerName: widget.receiverName,
                  video: false,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Video call',
            icon: const Icon(Icons.videocam),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CallPage(
                  peerId: widget.receiverId,
                  peerName: widget.receiverName,
                  video: true,
                ),
              ),
            ),
          ),
        ],
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: purple,
              radius: 17,
              child: Text(
                widget.receiverName.isEmpty
                    ? '?'
                    : widget.receiverName[0].toUpperCase(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(widget.receiverName)),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: !chatReady
                ? Center(
                    child: chatError != null
                        ? Text('Chat error: $chatError')
                        : const CircularProgressIndicator(),
                  )
                : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: db
                        .collection('chats')
                        .doc(chatId)
                        .collection('messages')
                        .orderBy('createdAt', descending: true)
                        .snapshots(includeMetadataChanges: true),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(
                          child: Text('Could not load messages.'),
                        );
                      }

                      if (!snapshot.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      final messages = snapshot.data!.docs;

                      if (messages.isEmpty) {
                        return const Center(
                          child: Text('Say hello to start chatting!'),
                        );
                      }

                      return ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.all(12),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final data = messages[index].data();
                          final isMe = data['senderId'] == myId;

                          return Align(
                            alignment: isMe
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              constraints: const BoxConstraints(
                                maxWidth: 290,
                              ),
                              margin: const EdgeInsets.symmetric(vertical: 5),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isMe ? purple : cardColor,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    (data['text'] ?? '').toString(),
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        formatTime(data['createdAt']),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.white70,
                                        ),
                                      ),
                                      if (isMe && messages[index].metadata.hasPendingWrites) ...[
                                        const SizedBox(width: 6),
                                        const Icon(Icons.schedule, size: 11, color: Colors.white70),
                                        const SizedBox(width: 3),
                                        const Text('Waiting to send', style: TextStyle(fontSize: 10, color: Colors.white70)),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Write a message...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      onSubmitted: (_) => sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: purple,
                    child: IconButton(
                      onPressed: sending || !chatReady ? null : sendMessage,
                      icon: const Icon(Icons.send),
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


// ---------------- GROUP CHATS ----------------

class CreateGroupPage extends StatefulWidget {
  const CreateGroupPage({super.key});

  @override
  State<CreateGroupPage> createState() => _CreateGroupPageState();
}

class _CreateGroupPageState extends State<CreateGroupPage> {
  final groupName = TextEditingController();
  final Set<String> selectedUsers = {};
  bool creating = false;

  Future<void> createGroup() async {
    final name = groupName.text.trim();
    final me = auth.currentUser;
    if (me == null || name.isEmpty || selectedUsers.isEmpty || creating) {
      showMessage(context, 'Enter a group name and select at least one person.');
      return;
    }

    setState(() => creating = true);
    try {
      final members = <String>{me.uid, ...selectedUsers}.toList()..sort();
      final ref = db.collection('chats').doc();
      final createWrite = ref.set({
        'isGroup': true,
        'groupName': name,
        'members': members,
        'createdBy': me.uid,
        'createdAt': Timestamp.now(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      createWrite.then<void>((_) {}, onError: (Object error) {
        if (mounted) showMessage(context, 'Group will sync when possible: $error');
      });

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => GroupChatPage(chatId: ref.id, groupName: name),
        ),
      );
    } catch (error) {
      if (mounted) showMessage(context, 'Could not create group: $error');
    } finally {
      if (mounted) setState(() => creating = false);
    }
  }

  @override
  void dispose() {
    groupName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final me = auth.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Create group')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: groupName,
              decoration: const InputDecoration(
                labelText: 'Group name',
                prefixIcon: Icon(Icons.groups_outlined),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Choose people'),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: db.collection('users').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Could not load users.'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final users = snapshot.data!.docs
                    .where((doc) => doc.id != me?.uid)
                    .toList();
                if (users.isEmpty) {
                  return const Center(child: Text('No other users yet.'));
                }
                return ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    final name = (user.data()['username'] ?? 'User').toString();
                    return CheckboxListTile(
                      value: selectedUsers.contains(user.id),
                      activeColor: purple,
                      secondary: CircleAvatar(
                        backgroundColor: purple,
                        child: Text(name.isEmpty ? '?' : name[0].toUpperCase()),
                      ),
                      title: Text(name),
                      onChanged: (checked) {
                        setState(() {
                          if (checked == true) {
                            selectedUsers.add(user.id);
                          } else {
                            selectedUsers.remove(user.id);
                          }
                        });
                      },
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: creating ? null : createGroup,
                  icon: const Icon(Icons.group_add),
                  label: Text(creating ? 'Creating...' : 'Create group'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GroupChatPage extends StatefulWidget {
  final String chatId;
  final String groupName;

  const GroupChatPage({
    super.key,
    required this.chatId,
    required this.groupName,
  });

  @override
  State<GroupChatPage> createState() => _GroupChatPageState();
}

class _GroupChatPageState extends State<GroupChatPage> {
  final messageController = TextEditingController();
  bool sending = false;

  Future<void> sendGroupMessage() async {
    final text = messageController.text.trim();
    final me = auth.currentUser;
    if (text.isEmpty || me == null || sending) return;

    setState(() => sending = true);
    var senderName = 'User';
    try {
      final userDoc = await db.collection('users').doc(me.uid)
          .get(const GetOptions(source: Source.cache));
      senderName = (userDoc.data()?['username'] ?? 'User').toString();
    } catch (_) {}

    final chat = db.collection('chats').doc(widget.chatId);
    final messageWrite = chat.collection('messages').doc().set({
      'text': text,
      'senderId': me.uid,
      'senderName': senderName,
      'createdAt': Timestamp.now(),
      'serverCreatedAt': FieldValue.serverTimestamp(),
    });
    messageWrite.then<void>((_) {}, onError: (Object error) {
      if (mounted) showMessage(context, 'Message could not sync: $error');
    });

    final chatWrite = chat.set({
      'lastMessage': text,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    chatWrite.then<void>((_) {}, onError: (Object error) {
      if (mounted) showMessage(context, 'Chat could not sync: $error');
    });

    messageController.clear();
    if (mounted) setState(() => sending = false);
  }

  String groupTime(dynamic timestamp) {
    if (timestamp is! Timestamp) return '';
    final date = timestamp.toDate().toLocal();
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final myId = auth.currentUser?.uid;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const CircleAvatar(
              backgroundColor: purple,
              child: Icon(Icons.groups),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(widget.groupName)),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: db.collection('chats').doc(widget.chatId)
                  .collection('messages')
                  .orderBy('createdAt', descending: true)
                  .snapshots(includeMetadataChanges: true),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Could not load messages.'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final messages = snapshot.data!.docs;
                if (messages.isEmpty) {
                  return const Center(child: Text('Start the group conversation.'));
                }
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final data = messages[index].data();
                    final isMe = data['senderId'] == myId;
                    final sender = (data['senderName'] ?? 'User').toString();
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 300),
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMe ? purple : cardColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!isMe)
                              Text(sender, style: const TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              )),
                            Text((data['text'] ?? '').toString()),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  groupTime(data['createdAt']),
                                  style: const TextStyle(fontSize: 10, color: Colors.white60),
                                ),
                                if (isMe && messages[index].metadata.hasPendingWrites) ...[
                                  const SizedBox(width: 6),
                                  const Icon(Icons.schedule, size: 11, color: Colors.white60),
                                  const SizedBox(width: 3),
                                  const Text('Waiting to send', style: TextStyle(fontSize: 10, color: Colors.white60)),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => sendGroupMessage(),
                      decoration: const InputDecoration(
                        hintText: 'Write a group message...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: sending ? null : sendGroupMessage,
                    icon: const Icon(Icons.send),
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

                       class CallPage extends StatefulWidget {
  final String peerId;
  final String peerName;
  final bool video;
  final String? incomingCallId;

  const CallPage({
    super.key,
    required this.peerId,
    required this.peerName,
    required this.video,
    this.incomingCallId,
  });

  @override
  State<CallPage> createState() => _CallPageState();
}

class _CallPageState extends State<CallPage> {
  RTCPeerConnection? peer;
  MediaStream? localStream;
  MediaStream? remoteStream;
  final RTCVideoRenderer localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer remoteRenderer = RTCVideoRenderer();
  String? callId;
  String status = 'Connecting...';
  bool connected = false;
  bool muted = false;
  bool cameraOff = false;
  bool ending = false;
  bool remoteDescriptionSet = false;
  StreamSubscription? callSubscription;
  StreamSubscription? candidateSubscription;
  final List<RTCIceCandidate> pendingCandidates = [];

  bool get isIncoming => widget.incomingCallId != null;

  @override
  void initState() {
    super.initState();
    callId = widget.incomingCallId;
    _startCall();
  }

  Future<void> _startCall() async {
    try {
      await localRenderer.initialize();
      await remoteRenderer.initialize();

      final iceServers = <Map<String, dynamic>>[
        {'urls': 'stun:stun.l.google.com:19302'},
        {'urls': 'stun:stun1.l.google.com:19302'},
      ];
      const turnUrl = String.fromEnvironment('TURN_URL');
      const turnUsername = String.fromEnvironment('TURN_USERNAME');
      const turnCredential = String.fromEnvironment('TURN_CREDENTIAL');
      if (turnUrl.isNotEmpty &&
          turnUsername.isNotEmpty &&
          turnCredential.isNotEmpty) {
        iceServers.add({
          'urls': turnUrl,
          'username': turnUsername,
          'credential': turnCredential,
        });
      }
      final config = {'iceServers': iceServers};
      peer = await createPeerConnection(config);
      localStream = await navigator.mediaDevices.getUserMedia({
        'audio': true,
        'video': widget.video
            ? {
                'facingMode': 'user',
                'width': {'ideal': 640},
                'height': {'ideal': 480},
              }
            : false,
      });
      localRenderer.srcObject = localStream;
      for (final track in localStream!.getTracks()) {
        await peer!.addTrack(track, localStream!);
      }

      peer!.onTrack = (event) {
        if (event.streams.isNotEmpty) {
          remoteStream = event.streams.first;
          remoteRenderer.srcObject = remoteStream;
          if (mounted) setState(() => status = 'Connected');
        }
      };
      peer!.onConnectionState = (state) {
        if (!mounted) return;
        setState(() {
          connected = state ==
              RTCPeerConnectionState.RTCPeerConnectionStateConnected;
          if (connected) status = 'Connected';
          if (state ==
              RTCPeerConnectionState.RTCPeerConnectionStateFailed) {
            status = 'Connection failed. Check your network.';
          }
          if (state ==
              RTCPeerConnectionState.RTCPeerConnectionStateDisconnected) {
            status = 'Reconnecting...';
          }
        });
      };

      final call = isIncoming
          ? db.collection('calls').doc(callId)
          : db.collection('calls').doc();
      callId = call.id;

      if (isIncoming) {
        final snap = await call.get();
        final data = snap.data();
        if (data == null || data['offer'] == null) {
          throw Exception('The caller offer was not found.');
        }
        await peer!.setRemoteDescription(RTCSessionDescription(
          data['offer']['sdp'],
          data['offer']['type'],
        ));
        remoteDescriptionSet = true;
        await _applyPendingCandidates();
      } else {
        final me = auth.currentUser!;
        final meDoc = await db.collection('users').doc(me.uid).get();
        await call.set({
          'callerId': me.uid,
          'calleeId': widget.peerId,
          'callerName': meDoc.data()?['username'] ?? 'User',
          'video': widget.video,
          // Do not notify the receiver until the SDP offer is ready.
          'status': 'preparing',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      peer!.onIceCandidate = (candidate) {
        if (candidate.candidate == null || callId == null) return;
        final collection = isIncoming
            ? 'calleeCandidates'
            : 'callerCandidates';
        db.collection('calls').doc(callId)
            .collection(collection).add({
          'candidate': candidate.candidate,
          'sdpMid': candidate.sdpMid,
          'sdpMLineIndex': candidate.sdpMLineIndex,
        });
      };

      final remoteCandidates = isIncoming
          ? 'callerCandidates'
          : 'calleeCandidates';
      candidateSubscription = call.collection(remoteCandidates)
          .snapshots().listen((snapshot) {
        for (final change in snapshot.docChanges) {
          if (change.type == DocumentChangeType.added) {
            final data = change.doc.data();
            if (data != null) {
              final candidate = RTCIceCandidate(
                data['candidate'],
                data['sdpMid'],
                data['sdpMLineIndex'],
              );
              if (remoteDescriptionSet) {
                peer?.addCandidate(candidate);
              } else {
                pendingCandidates.add(candidate);
              }
            }
          }
        }
      });

      callSubscription = call.snapshots().listen((snapshot) async {
        final data = snapshot.data();
        if (data == null || !mounted) return;
        if (data['status'] == 'rejected' || data['status'] == 'ended') {
          setState(() => status =
              data['status'] == 'rejected' ? 'Call declined' : 'Call ended');
          await endCall(updateStatus: false);
          return;
        }
        if (!isIncoming && data['answer'] != null &&
            !remoteDescriptionSet && peer != null) {
          final answer = data['answer'];
          await peer!.setRemoteDescription(RTCSessionDescription(
            answer['sdp'], answer['type'],
          ));
          remoteDescriptionSet = true;
          await _applyPendingCandidates();
          if (mounted) setState(() => status = 'Connecting...');
        }
      });

      if (isIncoming) {
        final answer = await peer!.createAnswer();
        await peer!.setLocalDescription(answer);
        await call.update({
          'answer': {'type': answer.type, 'sdp': answer.sdp},
          'status': 'accepted',
          'acceptedAt': FieldValue.serverTimestamp(),
        });
        if (mounted) setState(() => status = 'Connecting...');
      } else {
        final offer = await peer!.createOffer();
        await peer!.setLocalDescription(offer);
        await call.update({
          'offer': {'type': offer.type, 'sdp': offer.sdp},
          'status': 'ringing',
        });
        if (mounted) setState(() => status = 'Ringing...');
      }
    } catch (error) {
      if (mounted) setState(() => status = 'Call error: $error');
    }
  }

  Future<void> _applyPendingCandidates() async {
    final queued = List<RTCIceCandidate>.from(pendingCandidates);
    pendingCandidates.clear();
    for (final candidate in queued) {
      await peer?.addCandidate(candidate);
    }
  }

  Future<void> endCall({bool updateStatus = true}) async {
    if (ending) return;
    ending = true;
    try {
      await callSubscription?.cancel();
      await candidateSubscription?.cancel();
      if (updateStatus && callId != null) {
        await db.collection('calls').doc(callId).set({
          'status': 'ended',
          'endedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
      for (final track in localStream?.getTracks() ?? <MediaStreamTrack>[]) {
        await track.stop();
      }
      await localStream?.dispose();
      await remoteStream?.dispose();
      await peer?.close();
      await localRenderer.dispose();
      await remoteRenderer.dispose();
    } catch (_) {}
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    callSubscription?.cancel();
    candidateSubscription?.cancel();
    for (final track in localStream?.getTracks() ?? <MediaStreamTrack>[]) {
      track.stop();
    }
    localStream?.dispose();
    remoteStream?.dispose();
    peer?.close();
    localRenderer.dispose();
    remoteRenderer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.video ? 'Video call' : 'Voice call'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: widget.video
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        RTCVideoView(
                          remoteRenderer,
                          objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                        ),
                        Positioned(
                          right: 14,
                          top: 14,
                          width: 112,
                          height: 158,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: RTCVideoView(
                              localRenderer,
                              mirror: true,
                              objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                            ),
                          ),
                        ),
                        if (!connected)
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.account_circle, size: 80),
                                const SizedBox(height: 12),
                                Text(widget.peerName),
                                const SizedBox(height: 8),
                                Text(status),
                              ],
                            ),
                          ),
                      ],
                    )
                  : Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircleAvatar(
                            radius: 48,
                            child: Icon(Icons.person, size: 52),
                          ),
                          const SizedBox(height: 18),
                          Text(widget.peerName,
                              style: const TextStyle(fontSize: 22)),
                          const SizedBox(height: 8),
                          Text(status),
                        ],
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 28, top: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filled(
                    onPressed: () {
                      muted = !muted;
                      for (final track in localStream?.getAudioTracks() ??
                          <MediaStreamTrack>[]) {
                        track.enabled = !muted;
                      }
                      setState(() {});
                    },
                    icon: Icon(muted ? Icons.mic_off : Icons.mic),
                  ),
                  const SizedBox(width: 24),
                  if (widget.video)
                    IconButton.filled(
                      onPressed: () {
                        cameraOff = !cameraOff;
                        for (final track in localStream?.getVideoTracks() ??
                            <MediaStreamTrack>[]) {
                          track.enabled = !cameraOff;
                        }
                        setState(() {});
                      },
                      icon: Icon(cameraOff
                          ? Icons.videocam_off
                          : Icons.videocam),
                    ),
                  const SizedBox(width: 24),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                        backgroundColor: Colors.red),
                    onPressed: () => endCall(),
                    icon: const Icon(Icons.call_end),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
