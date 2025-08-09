import 'package:financetracker/views/login.dart';
import 'package:flutter/material.dart';
import '../services/authservice.dart';

class ProfilePage extends StatefulWidget {
  ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String username = 'User';
  String email = 'user@example.com';

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final name = await AuthService.getUsername();
    final userEmail = await AuthService.getEmail();
    setState(() {
      username = name ?? 'User';
      email = userEmail ?? 'user@example.com';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 30),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey,
                  child: Icon(Icons.perm_identity_outlined,
                  size: 36,
                  color: Colors.white,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  username,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  email,
                  style: TextStyle(color: Colors.grey),
                ),
                SizedBox(height: 30),

                profileOption(
                  icon: Icons.person,
                  text: 'Edit Profile',
                  iconColor: Colors.deepPurple,
                  onTap: () {
                    final _nameController = TextEditingController(text: username);
                    showDialog(context: context,
                        builder: (context) {
                      return AlertDialog(
                        title: Text("Edit Username"),
                        content: TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: "Enter new username",
                            border: OutlineInputBorder(),
                          ),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context),
                              child: Text("Cancel")),
                          ElevatedButton(onPressed: () async {
                            String newName = _nameController.text.trim();
                            if(newName.isNotEmpty) {
                              await AuthService.updateUsername(newName);
                              setState(() {
                                username = newName;
                              });
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Username updated successfully")),
                              );
                            }
                          },
                              child: Text("Save")),
                        ],
                      );
                        });

                  },
                ),
                profileOption(
                  icon: Icons.settings,
                  text: 'Settings',
                  iconColor: Colors.green,
                  onTap: () {},
                ),
                profileOption(
                  icon: Icons.lock,
                  text: 'Privacy Policy',
                  iconColor: Colors.grey,
                  onTap: () {},
                ),
                profileOption(
                  icon: Icons.logout,
                  text: 'Logout',
                  iconColor: Colors.red,
                  onTap: () async {
                    await AuthService.logoutUser();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Logged out successfully")),
                    );
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Login()));
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget profileOption({
    required IconData icon,
    required String text,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(vertical: 6),
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: iconColor.withOpacity(0.1),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(text, style: TextStyle(fontSize: 16)),
      trailing: Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
