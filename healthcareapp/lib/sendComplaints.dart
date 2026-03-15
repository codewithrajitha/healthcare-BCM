import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ComplaintPage extends StatefulWidget {
  const ComplaintPage({super.key});

  @override
  State<ComplaintPage> createState() => _ComplaintPageState();
}

class _ComplaintPageState extends State<ComplaintPage> {
  final _complaintController = TextEditingController();
  List complaints = [];
  String? baseUrl;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchComplaints();
  }

  Future<void> _fetchComplaints() async {
    setState(() => _loading = true);

    final sh = await SharedPreferences.getInstance();
    baseUrl = sh.getString("url") ?? "";
    String? patientId = sh.getString("lid");

    final response = await http.post(
      Uri.parse("$baseUrl/myapp/patient_view_complaints/"),
      body: {"patient_id": patientId},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['success'] == true) {
        setState(() {
          complaints = data['complaints'];
        });
      }
    }

    setState(() => _loading = false);
  }

  Future<void> _sendComplaint() async {
    final sh = await SharedPreferences.getInstance();
    String? patientId = sh.getString("lid");

    final response = await http.post(
      Uri.parse("$baseUrl/myapp/patient_send_complaint/"),
      body: {
        "patient_id": patientId,
        "complaints": _complaintController.text.trim(),
      },
    );

    final data = json.decode(response.body);

    if (data['success'] == true) {
      _complaintController.clear();
      _fetchComplaints();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Complaint sent successfully")),
      );
    }
  }

  void _showAddComplaintDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add Complaint"),
        content: TextField(
          controller: _complaintController,
          decoration: const InputDecoration(
            hintText: "Enter your complaint...",
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _sendComplaint();
            },
            child: const Text("Send"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Complaints"),
        backgroundColor: const Color(0xFF1E88E5),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddComplaintDialog, // open form in dialog
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : complaints.isEmpty
          ? const Center(child: Text("No complaints found"))
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: complaints.length,
        itemBuilder: (context, index) {
          final c = complaints[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(c['Complaints']),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Reply: ${c['Reply']}"),
                  Text("Date: ${c['Date']}"),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}