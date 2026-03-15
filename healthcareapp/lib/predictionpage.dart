import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PredictionPage extends StatefulWidget {
  @override
  _PredictionsListState createState() => _PredictionsListState();
}

class _PredictionsListState extends State<PredictionPage> {
  bool _isLoading = false; // Added to handle UI state

  final List<Map<String, dynamic>> symptoms = [
    {"name": "Itching", "isChecked": false},
    {"name": "Skin Rash", "isChecked": false},
    {"name": "Continuous Sneezing", "isChecked": false},
    {"name": "Shivering", "isChecked": false},
    {"name": "Joint Pain", "isChecked": false},
    {"name": "Stomach Pain", "isChecked": false},
    {"name": "Vomiting", "isChecked": false},
    {"name": "Fatigue", "isChecked": false},
    {"name": "Cough", "isChecked": false},
    {"name": "High Fever", "isChecked": false},
    {"name": "Headache", "isChecked": false},
    {"name": "Nausea", "isChecked": false},
    {"name": "Chest Pain", "isChecked": false},
    {"name": "Dizziness", "isChecked": false},
    {"name": "Muscle Pain", "isChecked": false},
  ];

  String getSelectedSymptoms() {
    return symptoms
        .where((s) => s['isChecked'] == true)
        .map((s) => s['name'])
        .join(",");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Disease Prediction'),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator()) // Shows loader
          : ListView.builder(
        itemCount: symptoms.length,
        itemBuilder: (context, index) {
          return CheckboxListTile(
            title: Text(symptoms[index]["name"]),
            value: symptoms[index]["isChecked"],
            onChanged: (bool? value) {
              setState(() {
                symptoms[index]["isChecked"] = value ?? false;
              });
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading ? null : _sendData,
        label: Text("Analyze Symptoms"),
        icon: Icon(Icons.analytics),
      ),
    );
  }

  void _sendData() async {
    String selected = getSelectedSymptoms();
    if (selected.isEmpty) {
      Fluttertoast.showToast(msg: "Please select at least one symptom");
      return;
    }

    setState(() => _isLoading = true);

    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      String? url = sh.getString('url');
      final response = await http.post(
        Uri.parse('$url/myapp/user_add_diseases/'),
        body: {"a": selected},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          _showResultDialog(data);
        } else {
          Fluttertoast.showToast(msg: data['message'] ?? "Prediction failed");
        }
      } else {
        Fluttertoast.showToast(msg: "Server Error: ${response.statusCode}");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Connection error: ${e.toString()}");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showResultDialog(Map data) {
    final List doctors = data['doctors'] ?? [];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Diagnosis & Referral'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Predicted:", style: TextStyle(fontWeight: FontWeight.bold)),
              Text(data['predicted_disease']),
              SizedBox(height: 10),
              Text("Specialist:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
              Text(data['recommended_dept']),
              SizedBox(height: 15),
              Text("Suggested Doctors:", style: TextStyle(fontWeight: FontWeight.bold)),
              ...doctors.map((doc) => ListTile(
                title: Text("${doc['Firstname']} ${doc['Lastname']}"),
                subtitle: Text("${doc['Qualification']} | Exp: ${doc['Exprience']}"),
              )).toList(),
              if (doctors.isEmpty) Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text("No specialists available in this department."),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Close")),
        ],
      ),
    );
  }}