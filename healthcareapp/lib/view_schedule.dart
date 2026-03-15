import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ViewSchedulesPage extends StatefulWidget {
  final int doctorId;

  const ViewSchedulesPage({super.key, required this.doctorId});

  @override
  State<ViewSchedulesPage> createState() => _ViewSchedulesPageState();
}

class _ViewSchedulesPageState extends State<ViewSchedulesPage> {
  List schedules = [];
  bool loading = true;
  String? baseUrl;
  String? patientId;

  @override
  void initState() {
    super.initState();
    fetchSchedules();
  }

  Future<void> fetchSchedules() async {
    final sh = await SharedPreferences.getInstance();
    baseUrl = sh.getString("url") ?? "";
    patientId = sh.getString("lid") ?? "";

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/myapp/patient_view_schedule/"),
        body: {
          'did': widget.doctorId.toString(),
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          setState(() {
            schedules = data['schedules'];
          });
        }
      }
    } catch (e) {
      print("Error loading schedule: $e");
    }

    setState(() => loading = false);
  }

  Future<void> bookSchedule(String scheduleId, String date) async {
    if (patientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Patient ID not found")),
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/myapp/book_schedule/"),
        body: {
          'sid': scheduleId,
          'pid': patientId.toString(),
        },
      );

      final data = json.decode(response.body);

      if (data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Booked Successfully!"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? "Booking failed"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print("Booking error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Doctor Schedule"),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : schedules.isEmpty
          ? const Center(
        child: Text(
          "No schedules available",
          style: TextStyle(fontSize: 18),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: schedules.length,
        itemBuilder: (context, index) {
          final item = schedules[index];

          return Card(
            elevation: 3,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Date: ${item['Date']}",
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text("From: ${item['Fromtime']}"),
                  Text("To: ${item['Totime']}"),

                  const SizedBox(height: 12),

                  // ---------------- BOOK BUTTON ----------------
                  ElevatedButton(
                    onPressed: () {
                      bookSchedule(
                        item['id'].toString(),
                        item['Date'].toString(),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "BOOK NOW",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
