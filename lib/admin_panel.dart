import 'package:flutter/material.dart';
import 'package:stok_takip_uygulamasi/db_helper.dart';
import 'package:stok_takip_uygulamasi/login_page.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  List<User> allUsers = [];
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  String _selectedRole = 'depo';

  @override
  void initState() {
    super.initState();
    _refreshUsers();
  }

  void _refreshUsers() async {
    final data = await DbHelper.instance.getAllUsers();
    setState(() => allUsers = data);
  }

  void _addUser() async {
    if (_userController.text.isEmpty || _passController.text.isEmpty) return;
    User newUser = User(
      username: _userController.text,
      password: _passController.text,
      role: _selectedRole,
    );
    await DbHelper.instance.addUser(newUser);
    _userController.clear();
    _passController.clear();
    _refreshUsers();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Kullanıcı Eklendi"), backgroundColor: Colors.green));
  }

  void _deleteUser(String username) async {
    await DbHelper.instance.deleteUser(username);
    _refreshUsers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Yönetici Paneli"),
        backgroundColor: Colors.red.shade800,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginPage())),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ÜST KISIM - EKLEME FORMU
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.shade800,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Card(
                elevation: 8,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Yeni Personel Tanımla", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(child: TextField(controller: _userController, decoration: const InputDecoration(labelText: "Kullanıcı Adı", prefixIcon: Icon(Icons.person)))),
                          const SizedBox(width: 10),
                          Expanded(child: TextField(controller: _passController, decoration: const InputDecoration(labelText: "Şifre", prefixIcon: Icon(Icons.key)))),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedRole,
                              decoration: const InputDecoration(labelText: "Yetki Seviyesi", prefixIcon: Icon(Icons.security)),
                              items: const [
                                DropdownMenuItem(value: "yonetici", child: Text("Yönetici")),
                                DropdownMenuItem(value: "depo", child: Text("Depo Sorumlusu")),
                                DropdownMenuItem(value: "satis", child: Text("Satış Personeli")),
                              ],
                              onChanged: (val) => setState(() => _selectedRole = val!),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton.icon(
                            onPressed: _addUser,
                            icon: const Icon(Icons.add_circle),
                            label: const Text("Ekle"),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            const Padding(
              padding: EdgeInsets.all(20.0),
              child: Align(alignment: Alignment.centerLeft, child: Text("Personel Listesi", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey))),
            ),

            // ALT KISIM - LİSTE
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: allUsers.length,
              itemBuilder: (context, index) {
                final user = allUsers[index];
                final isManager = user.role == 'yonetici';
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: isManager ? Colors.red.shade100 : Colors.blue.shade100,
                      child: Icon(isManager ? Icons.admin_panel_settings : Icons.person, color: isManager ? Colors.red : Colors.blue),
                    ),
                    title: Text(user.username ?? "Bilinmiyor", style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(user.role?.toUpperCase() ?? "", style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => _deleteUser(user.username!),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}