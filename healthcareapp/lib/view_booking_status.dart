import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:healthcareapp/send_feedback.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';


class ViewBookingsPage extends StatefulWidget {
  const ViewBookingsPage({super.key});

  @override
  State<ViewBookingsPage> createState() => _ViewBookingsPageState();
}

class _ViewBookingsPageState extends State<ViewBookingsPage> {
  List bookings = [];
  bool loading = true;
  String? baseUrl;
  String? patientId;

  static const Color primaryBlue = Color(0xFF4A7FC1);

  @override
  void initState() {
    super.initState();
    loadAndFetchBookings();
  }
  void _showSnack(String message, {bool error = true}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : primaryBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Future<void> loadAndFetchBookings() async {
    final prefs = await SharedPreferences.getInstance();
    baseUrl = prefs.getString("url")?.trim();
    patientId = prefs.getString("lid");

    if (baseUrl == null || baseUrl!.isEmpty || patientId == null) {
      _showSnack("Server not configured. Please set IP in settings.", error: true);
      setState(() => loading = false);
      return;
    }

    if (!baseUrl!.endsWith('/')) baseUrl = '$baseUrl/';
    await fetchBookings();
  }

  Future<void> fetchBookings() async {
    try {
      final response = await http.post(
        Uri.parse("${baseUrl}myapp/patient_view_booking_status/"),
        body: {'pid': patientId},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          setState(() {
            bookings = data['bookings'] ?? [];
          });
        } else {
          _showSnack(data['message'] ?? "Failed to load bookings");
        }
      } else {
        _showSnack("Server error: ${response.statusCode}");
      }
    } catch (e) {
      _showSnack("Network error. Please check connection.");
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }


  Future<void> openPrescription(String bookingId) async {
    try {
      final response = await http.post(
        Uri.parse("${baseUrl}myapp/download_prescription_pdf/"),
        body: {"booking_id": bookingId},
      );

      if (response.statusCode != 200) {
        _showSnack("Failed to fetch prescription");
        return;
      }

      final data = json.decode(response.body);

      final Uri pdfUri = Uri.parse(data['pdf_url']);
      await launchUrl(
        pdfUri,
        mode: LaunchMode.externalApplication,
      );

    } catch (e) {
      _showSnack("Failed to open prescription");
    }
  }




  Future<void> viewReport(String bookingId) async {
    try {
      final response = await http.post(
        Uri.parse("${baseUrl}myapp/patient_view_report/"),
        body: {"booking_id": bookingId},
      );

      final data = json.decode(response.body);

      if (data['success'] == true && mounted) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: const [
                Icon(Icons.medical_information, color: primaryBlue),
                SizedBox(width: 10),
                Text("Medical Report", style: TextStyle(color: primaryBlue)),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoRow("Date", data['date'] ?? 'N/A'),
                  const Divider(height: 20),
                  _infoRow("Prescription", data['prescription'] ?? 'Not provided'),
                  const SizedBox(height: 16),
                  _infoRow("Doctor's Report", data['report'] ?? 'No report added'),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.download_rounded),
                      label: const Text("Download PDF Prescription"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        openPrescription(bookingId);
                      },
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Close", style: TextStyle(color: primaryBlue)),
              ),
            ],
          ),
        );
      } else {
        _showSnack(data['message'] ?? "No report available");
      }
    } catch (e) {
      _showSnack("Failed to load report");
    }
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 15, color: Colors.black87),
          children: [
            TextSpan(text: "$label: ", style: const TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Bookings"),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 4,
        shadowColor: primaryBlue.withOpacity(0.3),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: primaryBlue))
          : baseUrl == null || baseUrl!.isEmpty
          ? Center(
        child: Text(
          "Server not configured.\nPlease set IP address.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: Colors.grey[700]),
        ),
      )
          : bookings.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              "No bookings found",
              style: TextStyle(fontSize: 20, color: Colors.grey[600]),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: () async {
          setState(() => loading = true);
          await fetchBookings();
        },
        color: primaryBlue,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: bookings.length,
          itemBuilder: (context, index) {
            final item = bookings[index];

            final status = (item['Status'] ?? 'Unknown').toString();
            final isBooked = status.toLowerCase() == 'booked';

            return Card(
              elevation: 6,
              shadowColor: primaryBlue.withOpacity(0.2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: primaryBlue.withOpacity(0.1),
                          child: const Icon(Icons.person, color: primaryBlue),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Dr. ${item['Doctor'] ?? 'Unknown'}",
                                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: primaryBlue),
                              ),
                              Text("Department: ${item['Department'] ?? 'N/A'}", style: const TextStyle(color: Colors.grey)),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const Divider(height: 30, thickness: 1),

                    _buildDetailRow(Icons.calendar_today, "Date", item['ScheduleDate'] ?? 'N/A'),
                    _buildDetailRow(Icons.access_time, "Time", "${item['Fromtime']} - ${item['Totime']}"),
                    _buildDetailRow(Icons.event, "Booked on", item['Date'] ?? 'N/A'),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        const Icon(Icons.info_outline, size: 20),
                        const SizedBox(width: 8),
                        const Text("Status: ", style: TextStyle(fontWeight: FontWeight.bold)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isBooked ? Colors.green : Colors.red,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            status,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.remove_red_eye, size: 18),
                            label: Text(
                              item['has_report'] == true ? "View Report" : "No Prescription",
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: item['has_report'] == true
                                  ? primaryBlue
                                  : Colors.grey,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: item['has_report'] == true
                                ? () => viewReport(item['id'].toString())
                                : () {
                              _showSnack("No prescription added");
                            },
                          ),

                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.feedback, size: 18),
                            label: const Text("Feedback"),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: primaryBlue,
                              side: BorderSide(color: primaryBlue),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddFeedbackPage(
                                    doctorId: item['Doctor_id'].toString(),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: primaryBlue),
          const SizedBox(width: 10),
          Text("$label: ", style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(value),
        ],
      ),
    );
  }
}