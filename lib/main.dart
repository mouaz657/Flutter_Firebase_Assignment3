import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyBK1eS7Hupaz_ihJ6qqPunpFu7lFgS3pOY",
      authDomain: "assignment3firebase-c159c.firebaseapp.com",
      databaseURL:
          "https://assignment3firebase-c159c-default-rtdb.firebaseio.com",
      projectId: "assignment3firebase-c159c",
      storageBucket: "assignment3firebase-c159c.firebasestorage.app",
      messagingSenderId: "659528885071",
      appId: "1:659528885071:web:cf95f2397bba16db279b3a",
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Firebase Assignment',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  // الاتصال بقاعدة البيانات (Realtime Database)
  final DatabaseReference _database = FirebaseDatabase.instance.ref("Users");

  // دالة إضافة البيانات (Requirement 2 & 5)
  void _addData() {
    if (_nameController.text.isEmpty || _emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please enter both Name and Email!'),
            backgroundColor: Colors.red),
      );
      return;
    }

    String id = _database.push().key!; // إنشاء ID فريد
    _database.child(id).set({
      'id': id,
      'name': _nameController.text,
      'email': _emailController.text,
    }).then((_) {
      // رسالة نجاح (Personal Enhancement)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Data Saved Successfully! 🎉'),
            backgroundColor: Colors.green),
      );
      _nameController.clear();
      _emailController.clear();
    });
  }

  // دالة الحذف (Requirement 4)
  void _deleteData(String id) {
    _database.child(id).remove().then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Data Deleted!'), backgroundColor: Colors.orange),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Firebase Data Storage')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // نموذج إدخال البيانات
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                  labelText: 'Name', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                  labelText: 'Email', border: OutlineInputBorder()),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: _addData,
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50)),
              child: const Text('Save Data'),
            ),
            const Divider(height: 40, thickness: 2),
            const Text('Stored Data:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            // عرض البيانات (Requirement 3)
            Expanded(
              child: StreamBuilder(
                stream: _database.onValue,
                builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData ||
                      snapshot.data!.snapshot.value == null) {
                    return const Center(
                        child: Text('No data found. Add some!'));
                  }

                  Map<dynamic, dynamic> map =
                      snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
                  List<dynamic> usersList = map.values.toList();

                  return ListView.builder(
                    itemCount: usersList.length,
                    itemBuilder: (context, index) {
                      return Card(
                        child: ListTile(
                          title: Text(usersList[index]['name'],
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(usersList[index]['email']),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () =>
                                _deleteData(usersList[index]['id']),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
