// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// class ChangePasswordPage extends StatefulWidget {
//   const ChangePasswordPage({super.key});
//
//   @override
//   State<ChangePasswordPage> createState() => _ChangePasswordPageState();
// }
//
// class _ChangePasswordPageState extends State<ChangePasswordPage> {
//   final _currentController = TextEditingController();
//   final _newController = TextEditingController();
//   final _confirmController = TextEditingController();
//
//   String? baseUrl;
//   bool _loading = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadBaseUrl();
//   }
//
//   Future<void> _loadBaseUrl() async {
//     final sh = await SharedPreferences.getInstance();
//     setState(() {
//       baseUrl = sh.getString("url") ?? "";
//     });
//   }
//
//   Future<void> _changePassword() async {
//     setState(() => _loading = true);
//
//     final sh = await SharedPreferences.getInstance();
//     String? patientId = sh.getString("lid");
//
//     final response = await http.post(
//       Uri.parse("$baseUrl/myapp/patient_change_password/"),
//       body: {
//         "current_password": _currentController.text.trim(),
//         "new_password": _newController.text.trim(),
//         "confirm_password": _confirmController.text.trim(),
//         "patient_id": patientId ?? "",
//       },
//     );
//
//     print("STATUS CODE: ${response.statusCode}");
//     print("BODY: ${response.body}");
//     setState(() => _loading = false);
//     if (response.statusCode == 200 && response.body.isNotEmpty) {
//       final data = json.decode(response.body);
//
//       if (data['success'] == true) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Password changed successfully")),
//         );
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(data['message'] ?? "Error")),
//         );
//       }
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Server error. Please try again.")),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Change Password"),
//         backgroundColor: const Color(0xFF1E88E5),
//       ),
//       body: _loading
//           ? const Center(child: CircularProgressIndicator())
//           : Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           children: [
//             TextField(
//               controller: _currentController,
//               obscureText: true,
//               decoration: const InputDecoration(
//                 labelText: "Current Password",
//               ),
//             ),
//             TextField(
//               controller: _newController,
//               obscureText: true,
//               decoration: const InputDecoration(
//                 labelText: "New Password",
//               ),
//             ),
//             TextField(
//               controller: _confirmController,
//               obscureText: true,
//               decoration: const InputDecoration(
//                 labelText: "Confirm Password",
//               ),
//             ),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: _changePassword,
//               child: const Text("Update Password"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }



import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  String? baseUrl;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadBaseUrl();
  }

  Future<void> _loadBaseUrl() async {
    final sh = await SharedPreferences.getInstance();
    setState(() {
      baseUrl = sh.getString("url") ?? "";
    });
  }

  Future<void> _changePassword() async {
    // Trigger form validation
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final sh = await SharedPreferences.getInstance();
    String? patientId = sh.getString("lid");

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/myapp/patient_change_password/"),
        body: {
          "current_password": _currentController.text.trim(),
          "new_password": _newController.text.trim(),
          "confirm_password": _confirmController.text.trim(),
          "patient_id": patientId ?? "",
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Password changed successfully")),
            );
            Navigator.pop(context); // Go back after success
          }
        } else {
          throw Exception(data['message'] ?? "Failed to change password");
        }
      } else {
        throw Exception("Server error");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Change Password")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20.0),
          children: [
            TextFormField(
              controller: _currentController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Current Password"),
              validator: (v) => v!.isEmpty ? "Enter current password" : null,
            ),
            TextFormField(
              controller: _newController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "New Password"),
              validator: (v) => (v!.length < 6) ? "Minimum 6 characters required" : null,
            ),
            TextFormField(
              controller: _confirmController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Confirm Password"),
              validator: (v) => (v != _newController.text) ? "Passwords do not match" : null,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _changePassword,
              child: const Text("Update Password"),
            ),
          ],
        ),
      ),
    );
  }
}