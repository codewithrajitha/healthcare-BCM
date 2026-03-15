import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:healthcareapp/view_doctors.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class ViewNearbyHospitalsPage extends StatefulWidget {
  const ViewNearbyHospitalsPage({super.key});

  @override
  State<ViewNearbyHospitalsPage> createState() =>
      _ViewNearbyHospitalsPageState();
}

class _ViewNearbyHospitalsPageState
    extends State<ViewNearbyHospitalsPage> {

  List hospitals = [];
  bool _loading = true;
  String? baseUrl;
  String searchText = "";

  @override
  void initState() {
    super.initState();
    _fetchHospitals();
  }

  Future<void> _fetchHospitals() async {

    setState(() => _loading = true);

    final sh = await SharedPreferences.getInstance();
    baseUrl = sh.getString("url") ?? "";
    String? loginId = sh.getString("lid");

    final response = await http.post(
      Uri.parse("$baseUrl/myapp/patient_view_nearby_hospitals/"),
      body: {
        "login_id": loginId,
        "search": searchText,
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['success'] == true) {
        setState(() {
          hospitals = data['hospitals'];
        });
      }
    }

    setState(() => _loading = false);
  }

  String _safeString(dynamic value, [String defaultValue = "N/A"]) {
    if (value == null) return defaultValue;
    return value.toString();
  }

  Future<void> _openMap(String lat, String lon) async {
    final Uri url = Uri.parse(
        "https://www.google.com/maps/search/?api=1&query=$lat,$lon");

    await launchUrl(url, mode: LaunchMode.externalApplication);

  }


  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Nearby Hospitals"),
        backgroundColor: const Color(0xFF1E88E5),
      ),
      body: Column(
        children: [

          // 🔍 SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search hospital...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                searchText = value;
                _fetchHospitals();
              },
            ),
          ),

          _loading
              ? const Expanded(
              child: Center(child: CircularProgressIndicator()))
              : hospitals.isEmpty
              ? const Expanded(
              child: Center(child: Text("No hospitals found")))
              : Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: hospitals.length,
              itemBuilder: (context, index) {

                final hosp = hospitals[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [

                        CircleAvatar(
                          radius: 35,
                          backgroundImage:
                          hosp['photo'] != null &&
                              hosp['photo']
                                  .toString()
                                  .isNotEmpty
                              ? NetworkImage(
                              "$baseUrl${hosp['photo']}")
                              : null,
                          child: (hosp['photo'] == null ||
                              hosp['photo']
                                  .toString()
                                  .isEmpty)
                              ? const Icon(Icons.local_hospital)
                              : null,
                        ),

                        const SizedBox(width: 16),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              Text(
                                _safeString(hosp['name']),
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold),
                              ),

                              const SizedBox(height: 6),

                              Text("Place: ${_safeString(hosp['place'])}"),
                              Text("Phone: ${_safeString(hosp['Phoneno'])}"),
                              Text("Distance: ${_safeString(hosp['distance'])} km"),

                              const SizedBox(height: 10),

                              Row(
                                children: [

                                  // 🗺 Navigate Button
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                    ),
                                    icon: const Icon(Icons.navigation, size: 18),
                                    label: const Text("Navigate"),
                                    onPressed: () {
                                      _openMap(
                                        hosp['latitude'].toString(),
                                        hosp['longitude'].toString(),
                                      );
                                    },
                                  ),

                                  const SizedBox(width: 10),

                                  // 👨‍⚕ View Doctors Button
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF1E88E5),
                                    ),
                                    icon: const Icon(Icons.medical_services, size: 18),
                                    label: const Text("Doctors"),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => ViewDoctorsPage(
                                            hospitalId: hosp['id'],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}