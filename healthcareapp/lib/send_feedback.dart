import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AddFeedbackPage extends StatefulWidget {
  final String doctorId;

  const AddFeedbackPage({super.key, required this.doctorId});

  @override
  State<AddFeedbackPage> createState() => _AddFeedbackPageState();
}

class _AddFeedbackPageState extends State<AddFeedbackPage>
    with TickerProviderStateMixin {
  final TextEditingController feedbackController = TextEditingController();
  final FocusNode _feedbackFocus = FocusNode();

  double rating = 0.0;
  bool isSubmitting = false;


  static const Color primaryBlue = Color(0xFF4A7FC1);

  late AnimationController _starAnimationController;
  late Animation<double> _starScaleAnimation;

  @override
  void initState() {
    super.initState();
    _starAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _starScaleAnimation = Tween<double>(begin: 1.0, end: 1.4).animate(
      CurvedAnimation(parent: _starAnimationController, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    feedbackController.dispose();
    _feedbackFocus.dispose();
    _starAnimationController.dispose();
    super.dispose();
  }

  bool validateForm() {
    if (feedbackController.text.trim().isEmpty) {
      _showSnack("Please write your feedback", error: true);
      return false;
    }
    if (feedbackController.text.trim().length < 10) {
      _showSnack("Feedback should be at least 10 characters", error: true);
      return false;
    }
    if (rating < 1) {
      _showSnack("Please give a star rating", error: true);
      return false;
    }
    return true;
  }

  void _showSnack(String message, {bool error = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(error ? Icons.error_outline : Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: error ? Colors.red : primaryBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> sendFeedback() async {
    if (!validateForm()) return;

    setState(() => isSubmitting = true);

    final prefs = await SharedPreferences.getInstance();
    final baseUrl = prefs.getString("url")?.trim();
    final patientId = prefs.getString("lid");

    if (baseUrl == null || patientId == null) {
      _showSnack("Session expired. Please login again.", error: true);
      setState(() => isSubmitting = false);
      return;
    }

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/myapp/patient_send_feedback/"),
        body: {
          'did': widget.doctorId,
          'pid': patientId,
          'feedback': feedbackController.text.trim(),
          'rating': rating.toStringAsFixed(1),
        },
      );

      final data = json.decode(response.body);

      if (data['success'] == true) {
        _showSnack("Thank you! Your feedback has been submitted.", error: false);
        Future.delayed(const Duration(milliseconds: 1000), () {
          if (mounted) Navigator.pop(context);
        });
      } else {
        _showSnack(data['message'] ?? "Failed to submit feedback", error: true);
      }
    } catch (e) {
      _showSnack("Network error. Please try again.", error: true);
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  void _onStarTap(int index) {
    setState(() {
      rating = (index + 1).toDouble();
    });
    _starAnimationController.forward().then((_) => _starAnimationController.reverse());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Give Feedback"),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 4,
        shadowColor: primaryBlue.withOpacity(0.3),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // Main Feedback Card
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: primaryBlue.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.rate_review, color: primaryBlue, size: 32),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          "How was your experience?",
                          softWrap: true,
                          overflow: TextOverflow.visible,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: primaryBlue,
                          ),
                        ),
                      ),
                    ],
                  ),


                  const SizedBox(height: 30),

                  // Feedback Text Field
                  TextField(
                    controller: feedbackController,
                    focusNode: _feedbackFocus,
                    maxLines: 6,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: "Share your feedback",
                      hintText: "Tell us about your visit, doctor's behavior, treatment, etc.",
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: primaryBlue.withOpacity(0.4)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: primaryBlue, width: 2),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF8FBFF),
                      contentPadding: const EdgeInsets.all(18),
                    ),
                  ),

                  const SizedBox(height: 35),

                  // Rating Section
                  const Text(
                    "Rate the Doctor",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: primaryBlue,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 6,
                      children: List.generate(5, (index) {
                        return GestureDetector(
                          onTap: () => _onStarTap(index),
                          child: AnimatedScale(
                            scale: (index + 1 == rating.toInt())
                                ? _starScaleAnimation.value
                                : 1.0,
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOutBack,
                            child: Icon(
                              index < rating ? Icons.star : Icons.star_border,
                              size: 40, // SAFE size
                              color: Colors.amber,
                            ),
                          ),
                        );
                      }),
                    ),
                  ),


                  const SizedBox(height: 16),

                  Center(
                    child: Text(
                      rating == 0
                          ? "Tap stars to rate"
                          : "${rating.toStringAsFixed(1)} / 5.0",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: rating == 0 ? Colors.grey[600] : primaryBlue,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton(
                      onPressed: isSubmitting ? null : sendFeedback,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryBlue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 6,
                        shadowColor: primaryBlue.withOpacity(0.4),
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      )
                          : const Text(
                        "Submit Feedback",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Center(
                    child: Text(
                      "Your feedback helps improve our services",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}