// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:healthcareapp/view_booking_status.dart';
// import 'package:healthcareapp/view_doctors.dart';
//
// class PatientHomePage extends StatefulWidget {
//   const PatientHomePage({super.key});
//
//   @override
//   State<PatientHomePage> createState() => _PatientHomePageState();
// }
//
// class _PatientHomePageState extends State<PatientHomePage> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Patient home page'),
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             Text('welcome'),
//             ElevatedButton(onPressed: (){
//               Navigator.push(context, MaterialPageRoute(builder: (builder)=>ViewDoctorsPage()));
//             }, child: Text('View Doctors')),
//             ElevatedButton(onPressed: (){
//               Navigator.push(context, MaterialPageRoute(builder: (builder)=>ViewBookingsPage()));
//             }, child: Text('View Booking Status')),
//           ],
//         ),
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';
// import 'package:healthcareapp/login.dart';
// import 'package:healthcareapp/view_booking_status.dart';
// import 'package:healthcareapp/view_doctors.dart';
//
// class PatientHomePage extends StatefulWidget {
//   const PatientHomePage({super.key});
//
//   @override
//   State<PatientHomePage> createState() => _PatientHomePageState();
// }
//
// class _PatientHomePageState extends State<PatientHomePage> {
//   final PageController _bannerController = PageController();
//   final PageController _servicesController = PageController();
//   int _currentBanner = 0;
//   int _currentService = 0;
//
//   final List<String> bannerImages = [
//     'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=800',
//     'https://images.unsplash.com/photo-1584982751601-97dcc096659c?w=800',
//     'https://images.unsplash.com/photo-1519494026892-80bbd2d6fd0d?w=800',
//   ];
//
//   final List<String> serviceImages = [
//     'https://images.unsplash.com/photo-1559757175-5700dde675bc?w=800',
//     'https://images.unsplash.com/photo-1538108149393-fbbd81895907?w=800',
//     'https://images.unsplash.com/photo-1516549655169-df83a0774514?w=800',
//     'https://images.unsplash.com/photo-1527613426441-4da17471b66d?w=800',
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Color(0xFF4A7FC1),
//       body: SafeArea(
//         child: Column(
//           children: [
//             // Header Section
//             Container(
//               padding: EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             'Health',
//                             style: TextStyle(
//                               fontSize: 28,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.white,
//                             ),
//                           ),
//                           Text(
//                             '+CARE',
//                             style: TextStyle(
//                               fontSize: 14,
//                               fontWeight: FontWeight.w600,
//                               color: Colors.white,
//                               letterSpacing: 2,
//                             ),
//                           ),
//                         ],
//                       ),
//                       IconButton(
//                         onPressed: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(builder: (builder) => LoginPage()),
//                           );
//                         },
//                         icon: Icon(
//                           Icons.logout,
//                           color: Colors.white,
//                           size: 28,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//
//             // Main Content Area
//             Expanded(
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: Color(0xFFF5F7FA),
//                   borderRadius: BorderRadius.only(
//                     topLeft: Radius.circular(30),
//                     topRight: Radius.circular(30),
//                   ),
//                 ),
//                 child: SingleChildScrollView(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       SizedBox(height: 24),
//
//                       // Welcome Text
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 20),
//                         child: Text(
//                           'Welcome',
//                           style: TextStyle(
//                             fontSize: 32,
//                             fontWeight: FontWeight.bold,
//                             color: Color(0xFF2C3E50),
//                           ),
//                         ),
//                       ),
//
//                       SizedBox(height: 24),
//
//                       // Banner Image Slider
//                       SizedBox(
//                         height: MediaQuery.of(context).size.height * 0.35,
//                         child: PageView.builder(
//                           controller: _bannerController,
//                           onPageChanged: (index) {
//                             setState(() {
//                               _currentBanner = index;
//                             });
//                           },
//                           itemCount: bannerImages.length,
//                           itemBuilder: (context, index) {
//                             return Container(
//                               margin: EdgeInsets.symmetric(horizontal: 20),
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(20),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: Colors.black.withOpacity(0.2),
//                                     blurRadius: 15,
//                                     offset: Offset(0, 8),
//                                   ),
//                                 ],
//                               ),
//                               child: ClipRRect(
//                                 borderRadius: BorderRadius.circular(20),
//                                 child: Image.network(
//                                   bannerImages[index],
//                                   fit: BoxFit.cover,
//                                   width: double.infinity,
//                                   errorBuilder: (context, error, stackTrace) {
//                                     return Container(
//                                       decoration: BoxDecoration(
//                                         gradient: LinearGradient(
//                                           colors: [
//                                             Color(0xFF4A7FC1),
//                                             Color(0xFF5CB85C),
//                                           ],
//                                         ),
//                                       ),
//                                       child: Center(
//                                         child: Icon(
//                                           Icons.image,
//                                           size: 60,
//                                           color: Colors.white.withOpacity(0.5),
//                                         ),
//                                       ),
//                                     );
//                                   },
//                                   loadingBuilder: (context, child, loadingProgress) {
//                                     if (loadingProgress == null) return child;
//                                     return Container(
//                                       decoration: BoxDecoration(
//                                         gradient: LinearGradient(
//                                           colors: [
//                                             Color(0xFF4A7FC1),
//                                             Color(0xFF5CB85C),
//                                           ],
//                                         ),
//                                       ),
//                                       child: Center(
//                                         child: CircularProgressIndicator(
//                                           color: Colors.white,
//                                         ),
//                                       ),
//                                     );
//                                   },
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//                       ),
//
//                       SizedBox(height: 16),
//
//                       // Banner Indicators
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: List.generate(
//                           bannerImages.length,
//                               (index) => Container(
//                             margin: EdgeInsets.symmetric(horizontal: 4),
//                             width: _currentBanner == index ? 24 : 8,
//                             height: 8,
//                             decoration: BoxDecoration(
//                               color: _currentBanner == index
//                                   ? Color(0xFF4A7FC1)
//                                   : Color(0xFF4A7FC1).withOpacity(0.3),
//                               borderRadius: BorderRadius.circular(4),
//                             ),
//                           ),
//                         ),
//                       ),
//
//                       SizedBox(height: 32),
//
//                       // Services Section Title
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 20),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Text(
//                               'Our Specialties',
//                               style: TextStyle(
//                                 fontSize: 22,
//                                 fontWeight: FontWeight.bold,
//                                 color: Color(0xFF2C3E50),
//                               ),
//                             ),
//                             Text(
//                               'View All',
//                               style: TextStyle(
//                                 fontSize: 14,
//                                 fontWeight: FontWeight.w600,
//                                 color: Color(0xFF4A7FC1),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//
//                       SizedBox(height: 16),
//
//                       // Services Image Slider
//                       SizedBox(
//                         height: MediaQuery.of(context).size.height * 0.3,
//                         child: PageView.builder(
//                           controller: _servicesController,
//                           onPageChanged: (index) {
//                             setState(() {
//                               _currentService = index;
//                             });
//                           },
//                           itemCount: serviceImages.length,
//                           itemBuilder: (context, index) {
//                             return Container(
//                               margin: EdgeInsets.symmetric(horizontal: 20),
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(20),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: Colors.black.withOpacity(0.15),
//                                     blurRadius: 15,
//                                     offset: Offset(0, 5),
//                                   ),
//                                 ],
//                               ),
//                               child: ClipRRect(
//                                 borderRadius: BorderRadius.circular(20),
//                                 child: Image.network(
//                                   serviceImages[index],
//                                   fit: BoxFit.cover,
//                                   width: double.infinity,
//                                   errorBuilder: (context, error, stackTrace) {
//                                     return Container(
//                                       decoration: BoxDecoration(
//                                         gradient: LinearGradient(
//                                           colors: [
//                                             Color(0xFF5CB85C),
//                                             Color(0xFF4A7FC1),
//                                           ],
//                                         ),
//                                       ),
//                                       child: Center(
//                                         child: Icon(
//                                           Icons.medical_services,
//                                           size: 50,
//                                           color: Colors.white.withOpacity(0.5),
//                                         ),
//                                       ),
//                                     );
//                                   },
//                                   loadingBuilder: (context, child, loadingProgress) {
//                                     if (loadingProgress == null) return child;
//                                     return Container(
//                                       decoration: BoxDecoration(
//                                         gradient: LinearGradient(
//                                           colors: [
//                                             Color(0xFF5CB85C),
//                                             Color(0xFF4A7FC1),
//                                           ],
//                                         ),
//                                       ),
//                                       child: Center(
//                                         child: CircularProgressIndicator(
//                                           color: Colors.white,
//                                         ),
//                                       ),
//                                     );
//                                   },
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//                       ),
//
//                       SizedBox(height: 16),
//
//                       // Services Indicators
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: List.generate(
//                           serviceImages.length,
//                               (index) => Container(
//                             margin: EdgeInsets.symmetric(horizontal: 4),
//                             width: _currentService == index ? 24 : 8,
//                             height: 8,
//                             decoration: BoxDecoration(
//                               color: _currentService == index
//                                   ? Color(0xFF5CB85C)
//                                   : Color(0xFF5CB85C).withOpacity(0.3),
//                               borderRadius: BorderRadius.circular(4),
//                             ),
//                           ),
//                         ),
//                       ),
//
//                       SizedBox(height: 32),
//
//                       // Info Card
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 20),
//                         child: Container(
//                           padding: EdgeInsets.all(20),
//                           decoration: BoxDecoration(
//                             gradient: LinearGradient(
//                               colors: [
//                                 Color(0xFF4A7FC1).withOpacity(0.1),
//                                 Color(0xFF5CB85C).withOpacity(0.1),
//                               ],
//                             ),
//                             borderRadius: BorderRadius.circular(16),
//                             border: Border.all(
//                               color: Color(0xFF4A7FC1).withOpacity(0.3),
//                               width: 1,
//                             ),
//                           ),
//                           child: Row(
//                             children: [
//                               Container(
//                                 padding: EdgeInsets.all(12),
//                                 decoration: BoxDecoration(
//                                   color: Color(0xFF4A7FC1),
//                                   shape: BoxShape.circle,
//                                 ),
//                                 child: Icon(
//                                   Icons.info_outline,
//                                   color: Colors.white,
//                                   size: 24,
//                                 ),
//                               ),
//                               SizedBox(width: 16),
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       'Healthcare Made Easy',
//                                       style: TextStyle(
//                                         fontSize: 16,
//                                         fontWeight: FontWeight.bold,
//                                         color: Color(0xFF2C3E50),
//                                       ),
//                                     ),
//                                     SizedBox(height: 4),
//                                     Text(
//                                       'Book appointments anytime, anywhere',
//                                       style: TextStyle(
//                                         fontSize: 13,
//                                         color: Color(0xFF7F8C8D),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//
//                       SizedBox(height: 30),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//
//             // Bottom Navigation Bar
//             Container(
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.1),
//                     blurRadius: 10,
//                     offset: Offset(0, -2),
//                   ),
//                 ],
//               ),
//               child: SafeArea(
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceAround,
//                     children: [
//                       _buildNavItem(Icons.home, 'Home', true, null),
//                       _buildNavItem(Icons.local_hospital, 'View Doctors', false, () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (builder) => ViewDoctorsPage(),
//                           ),
//                         );
//                       }),
//                       _buildNavItem(Icons.calendar_today, 'Booking Status', false, () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (builder) => ViewBookingsPage(),
//                           ),
//                         );
//                       }),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildNavItem(IconData icon, String label, bool isActive, VoidCallback? onTap) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(
//             icon,
//             color: isActive ? Color(0xFF4A7FC1) : Color(0xFF95A5A6),
//             size: 24,
//           ),
//           SizedBox(height: 4),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 10,
//               color: isActive ? Color(0xFF4A7FC1) : Color(0xFF95A5A6),
//               fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:healthcareapp/login.dart';
import 'package:healthcareapp/predictionpage.dart';
import 'package:healthcareapp/sendComplaints.dart';
import 'package:healthcareapp/view_booking_status.dart';
import 'package:healthcareapp/view_doctors.dart';
import 'package:healthcareapp/view_hospitals.dart';

import 'change_password.dart';

class PatientHomePage extends StatefulWidget {
  const PatientHomePage({super.key});

  @override
  State<PatientHomePage> createState() => _PatientHomePageState();
}

class _PatientHomePageState extends State<PatientHomePage> {
  final PageController _bannerController = PageController();
  final PageController _servicesController = PageController();
  int _currentBanner = 0;
  int _currentService = 0;

  final List<Map<String, String>> bannerImages = [
    {
      'image': 'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=800',
      'title': 'Expert Healthcare',
      'subtitle': 'Professional medical care at your fingertips',
    },
    {
      'image': 'https://images.unsplash.com/photo-1584982751601-97dcc096659c?w=800',
      'title': 'Book Appointments',
      'subtitle': 'Schedule visits with top specialists',
    },
    {
      'image': 'https://images.unsplash.com/photo-1519494026892-80bbd2d6fd0d?w=800',
      'title': '24/7 Emergency Care',
      'subtitle': 'Always here when you need us',
    },
  ];

  final List<Map<String, String>> serviceImages = [
    {
      'image': 'https://images.unsplash.com/photo-1559757175-5700dde675bc?w=800',
      'title': 'Neurology',
      'subtitle': 'Heart specialists available',
    },
    {
      'image': 'https://images.unsplash.com/photo-1538108149393-fbbd81895907?w=800',
      'title': 'Emergency Services',
      'subtitle': 'Immediate medical attention',
    },
    {
      'image': 'https://images.unsplash.com/photo-1516549655169-df83a0774514?w=800',
      'title': 'Laboratory',
      'subtitle': 'Advanced diagnostic testing',
    },
    {
      'image': 'https://images.unsplash.com/photo-1527613426441-4da17471b66d?w=800',
      'title': 'Consultations',
      'subtitle': 'Expert medical advice',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF4A7FC1),
      body: SafeArea(
        child: Column(
          children: [
            // Header Section
        Container(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Health',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '+CARE',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (builder) => ChangePasswordPage()),
                        );
                      },
                      icon: Icon(
                        Icons.lock_reset, // Change password icon
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (builder) => LoginPage()),
                        );
                      },
                      icon: Icon(
                        Icons.logout,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),

            // Main Content Area
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Color(0xFFF5F7FA),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 24),

                      // Welcome Text
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          'Welcome',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C3E50),
                          ),
                        ),
                      ),

                      SizedBox(height: 24),

                      // Banner Image Slider - Full Screen
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.4,
                        child: PageView.builder(
                          controller: _bannerController,
                          onPageChanged: (index) {
                            setState(() {
                              _currentBanner = index;
                            });
                          },
                          itemCount: bannerImages.length,
                          itemBuilder: (context, index) {
                            final banner = bannerImages[index];
                            return Container(
                              margin: EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 20,
                                    offset: Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    // Background Image
                                    Image.network(
                                      banner['image']!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                Color(0xFF4A7FC1),
                                                Color(0xFF5CB85C),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                      loadingBuilder: (context, child, loadingProgress) {
                                        if (loadingProgress == null) return child;
                                        return Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                Color(0xFF4A7FC1),
                                                Color(0xFF5CB85C),
                                              ],
                                            ),
                                          ),
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    // Dark Overlay
                                    Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.black.withOpacity(0.3),
                                            Colors.black.withOpacity(0.7),
                                          ],
                                        ),
                                      ),
                                    ),
                                    // Text Content
                                    Positioned(
                                      bottom: 40,
                                      left: 30,
                                      right: 30,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            banner['title']!,
                                            style: TextStyle(
                                              fontSize: 32,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                              shadows: [
                                                Shadow(
                                                  blurRadius: 10,
                                                  color: Colors.black.withOpacity(0.5),
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(height: 8),
                                          Text(
                                            banner['subtitle']!,
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: Colors.white.withOpacity(0.95),
                                              shadows: [
                                                Shadow(
                                                  blurRadius: 8,
                                                  color: Colors.black.withOpacity(0.5),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      SizedBox(height: 16),

                      // Banner Indicators
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          bannerImages.length,
                              (index) => Container(
                            margin: EdgeInsets.symmetric(horizontal: 4),
                            width: _currentBanner == index ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _currentBanner == index
                                  ? Color(0xFF4A7FC1)
                                  : Color(0xFF4A7FC1).withOpacity(0.3),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 32),

                      // Services Section Title
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Our Specialties',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2C3E50),
                              ),
                            ),
                            // Text(
                            //   'View All',
                            //   style: TextStyle(
                            //     fontSize: 14,
                            //     fontWeight: FontWeight.w600,
                            //     color: Color(0xFF4A7FC1),
                            //   ),
                            // ),
                          ],
                        ),
                      ),

                      SizedBox(height: 16),

                      // Services Image Slider - Full Screen
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.35,
                        child: PageView.builder(
                          controller: _servicesController,
                          onPageChanged: (index) {
                            setState(() {
                              _currentService = index;
                            });
                          },
                          itemCount: serviceImages.length,
                          itemBuilder: (context, index) {
                            final service = serviceImages[index];
                            return Container(
                              margin: EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.25),
                                    blurRadius: 20,
                                    offset: Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    // Background Image
                                    Image.network(
                                      service['image']!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                Color(0xFF5CB85C),
                                                Color(0xFF4A7FC1),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                      loadingBuilder: (context, child, loadingProgress) {
                                        if (loadingProgress == null) return child;
                                        return Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                Color(0xFF5CB85C),
                                                Color(0xFF4A7FC1),
                                              ],
                                            ),
                                          ),
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    // Dark Overlay
                                    Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.black.withOpacity(0.2),
                                            Colors.black.withOpacity(0.6),
                                          ],
                                        ),
                                      ),
                                    ),
                                    // Text Content
                                    Positioned(
                                      bottom: 30,
                                      left: 30,
                                      right: 30,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.2),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              'SPECIALTY',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                                letterSpacing: 1.5,
                                              ),
                                            ),
                                          ),
                                          SizedBox(height: 12),
                                          Text(
                                            service['title']!,
                                            style: TextStyle(
                                              fontSize: 28,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                              shadows: [
                                                Shadow(
                                                  blurRadius: 10,
                                                  color: Colors.black.withOpacity(0.5),
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(height: 6),
                                          Text(
                                            service['subtitle']!,
                                            style: TextStyle(
                                              fontSize: 15,
                                              color: Colors.white.withOpacity(0.95),
                                              shadows: [
                                                Shadow(
                                                  blurRadius: 8,
                                                  color: Colors.black.withOpacity(0.5),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      SizedBox(height: 16),

                      // Services Indicators
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          serviceImages.length,
                              (index) => Container(
                            margin: EdgeInsets.symmetric(horizontal: 4),
                            width: _currentService == index ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _currentService == index
                                  ? Color(0xFF5CB85C)
                                  : Color(0xFF5CB85C).withOpacity(0.3),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 32),

                      // Info Card
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0xFF4A7FC1).withOpacity(0.1),
                                Color(0xFF5CB85C).withOpacity(0.1),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Color(0xFF4A7FC1).withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Color(0xFF4A7FC1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.info_outline,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Healthcare Made Easy',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF2C3E50),
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Book appointments anytime, anywhere',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF7F8C8D),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 30),

                      // Prediction Button
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PredictionPage(),
                                ),
                              );
                            },
                            icon: Icon(Icons.psychology),
                            label: Text(
                              'AI Symptom Prediction',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF4A7FC1),
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Navigation Bar
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNavItem(Icons.home, 'Home', true, null),
                      _buildNavItem(Icons.local_hospital, 'View Hospitals', false, () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (builder) => ViewNearbyHospitalsPage(),
                          ),
                        );
                      }),
                      _buildNavItem(Icons.calendar_today, 'Booking Status', false, () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (builder) => ViewBookingsPage(),
                          ),
                        );
                      }), _buildNavItem(Icons.report, 'Complaint', false, () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (builder) => ComplaintPage(),
                          ),
                        );
                      }),
                    ],
                  ),
                ),


              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? Color(0xFF4A7FC1) : Color(0xFF95A5A6),
            size: 24,
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isActive ? Color(0xFF4A7FC1) : Color(0xFF95A5A6),
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}