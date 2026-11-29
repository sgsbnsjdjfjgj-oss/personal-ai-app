import 'package:flutter/material.dart';

void main() => runApp(PersonalAIApp());

class ChatMessage {
  final String text;
  final bool fromUser;
  ChatMessage(this.text, this.fromUser);
}

class AppState extends ChangeNotifier {
  String aiName = 'AI Assistant';
  bool isMale = false;
  bool isBangla = false;
  final List<ChatMessage> messages = [];

  void setName(String n) {
    if (n.trim().isEmpty) return;
    aiName = n.trim();
    notifyListeners();
  }

  void setMale(bool v) {
    isMale = v;
    notifyListeners();
  }

  void setBangla(bool v) {
    isBangla = v;
    notifyListeners();
  }

  void send(String text) {
    if (text.trim().isEmpty) return;
    messages.add(ChatMessage(text.trim(), true));
    messages.add(ChatMessage(
        isBangla
            ? 'আমি $aiName। আমার ব্রেইন পরের ধাপে যোগ হবে।'
            : 'I am $aiName. My brain will be added in the next step.',
        false));
    notifyListeners();
  }
}

final AppState appState = AppState();

const Color kBg = Color(0xFF050B1F);
const Color kPanel = Color(0xFF0D1B3E);
const Color kBlue = Color(0xFF2D7BFF);

class PersonalAIApp extends StatelessWidget {
  PersonalAIApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Personal AI',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kBg,
        primaryColor: kBlue,
      ),
      home: MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  MainShell({Key? key}) : super(key: key);

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [HomeScreen(), ChatScreen(), SettingsScreen()];
    return Scaffold(
      body: SafeArea(child: pages[index]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        backgroundColor: kPanel,
        selectedItemColor: kBlue,
        unselectedItemColor: Colors.white54,
        onTap: (i) => setState(() => index = i),
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(appState.aiName,
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: kBlue)),
              SizedBox(height: 4),
              Text('AI Assistant', style: TextStyle(color: Colors.white70)),
              SizedBox(height: 24),
              Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: kPanel,
                  border: Border.all(color: kBlue, width: 3),
                ),
                child: Icon(appState.isMale ? Icons.face : Icons.face_3,
                    size: 110, color: kBlue),
              ),
              SizedBox(height: 24),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 32),
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: kPanel, borderRadius: BorderRadius.circular(16)),
                child: Text(
                  appState.isBangla
                      ? 'হ্যালো! আমি ${appState.aiName}। আজ কীভাবে সাহায্য করতে পারি?'
                      : 'Hello! I am ${appState.aiName}. How can I help you today?',
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 28),
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Voice will be added in a later step')));
                },
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: kBlue,
                      boxShadow: [
                        BoxShadow(
                            color: kBlue.withOpacity(0.6), blurRadius: 24)
                      ]),
                  child: Icon(Icons.mic, size: 44, color: Colors.white),
                ),
              ),
              SizedBox(height: 8),
              Text('Tap to Speak', style: TextStyle(color: Colors.white70)),
            ],
          ),
        );
      },
    );
  }
}

class ChatScreen extends StatefulWidget {
  ChatScreen({Key? key}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void submit() {
    appState.send(controller.text);
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final msgs = appState.messages;
        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(14),
              color: kPanel,
              child: Text(appState.aiName,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(12),
                itemCount: msgs.length,
                itemBuilder: (context, i) {
                  final m = msgs[i];
                  return Align(
                    alignment: m.fromUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 4),
                      padding: EdgeInsets.all(12),
                      constraints: BoxConstraints(maxWidth: 280),
                      decoration: BoxDecoration(
                        color: m.fromUser ? kBlue : kPanel,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(m.text),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      onSubmitted: (_) => submit(),
                      decoration: InputDecoration(
                        hintText: 'Type your message here...',
                        filled: true,
                        fillColor: kPanel,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: kBlue,
                    child: IconButton(
                        icon: Icon(Icons.send, color: Colors.white),
                        onPressed: submit),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class SettingsScreen extends StatefulWidget {
  SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController nameController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: appState.aiName);
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        return ListView(
          padding: EdgeInsets.all(20),
          children: [
            Text('Settings',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 24),
            Text('AI Name'),
            SizedBox(height: 8),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                hintText: 'Type a name for your AI',
                filled: true,
                fillColor: kPanel,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                appState.setName(nameController.text);
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Name saved: ${appState.aiName}')));
              },
              child: Text('Save Name'),
            ),
            SizedBox(height: 28),
            Text('Gender'),
            SizedBox(height: 8),
            Wrap(
              spacing: 10,
              children: [
                ChoiceChip(
                  label: Text('Male'),
                  selected: appState.isMale,
                  onSelected: (_) => appState.setMale(true),
                ),
                ChoiceChip(
                  label: Text('Female'),
                  selected: !appState.isMale,
                  onSelected: (_) => appState.setMale(false),
                ),
              ],
            ),
            SizedBox(height: 28),
            Text('Language'),
            SizedBox(height: 8),
            Wrap(
              spacing: 10,
              children: [
                ChoiceChip(
                  label: Text('Bangla'),
                  selected: appState.isBangla,
                  onSelected: (_) => appState.setBangla(true),
                ),
                ChoiceChip(
                  label: Text('English'),
                  selected: !appState.isBangla,
                  onSelected: (_) => appState.setBangla(false),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
