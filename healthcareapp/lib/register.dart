import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PatientRegisterPage extends StatefulWidget {
  const PatientRegisterPage({super.key});

  @override
  State<PatientRegisterPage> createState() => _PatientRegisterPageState();
}

class _PatientRegisterPageState extends State<PatientRegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final firstnameController = TextEditingController();
  final lastnameController = TextEditingController();
  final phonenoController = TextEditingController();
  final dobController = TextEditingController();
  final emailController = TextEditingController();
  final proofTypeController = TextEditingController();
  final proofNumController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  String? _selectedGender;
  File? _photo;
  bool _isLoading = false;
  String? _photoError;

  Future<void> _pickPhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (picked != null) {
        final file = File(picked.path);
        final fileSize = await file.length();
        if (fileSize > 5 * 1024 * 1024) {
          setState(() => _photoError = 'Photo must be less than 5MB');
          _showSnack('Photo size must be less than 5MB');
          return;
        }
        setState(() {
          _photo = file;
          _photoError = null;
        });
      }
    } catch (e) {
      _showSnack('Failed to pick photo');
    }
  }

  Future<void> _pickDOB() async {
    final now = DateTime.now();
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 18),
      firstDate: DateTime(now.year - 120),
      lastDate: now,
    );

    if (picked != null) {
      setState(() {
        dobController.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  void _showSnack(String msg, {bool error = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required';
    return null;
  }

  String? _validateName(String? value) {
    final error = _validateRequired(value, 'Name');
    if (error != null) return error;
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value!.trim())) {
      return 'Only letters and spaces allowed';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    final error = _validateRequired(value, 'Phone number');
    if (error != null) return error;
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value!.trim())) {
      return 'Enter valid 10-digit Indian mobile number[6-9]';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final error = _validateRequired(value, 'Email');
    if (error != null) return error;
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value!.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }
  String? _validateDOB(String? value) {
    // Check if empty
    if (value == null || value.trim().isEmpty) {
      return 'Date of birth is required';
    }

    DateTime? parsedDate;
    try {
      parsedDate = DateTime.parse(value.trim());
    } catch (e) {
      return 'Invalid date format. Use YYYY-MM-DD';
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // DOB cannot be in the future
    if (parsedDate.isAfter(today)) {
      return 'Date of birth cannot be in the future';
    }

    // Optional: Restrict unreasonably old dates (e.g., older than 120 years)
    final minDate = DateTime(now.year - 120, now.month, now.day);
    if (parsedDate.isBefore(minDate)) {
      return 'Date of birth seems too far in the past';
    }

    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value != passwordController.text) return 'Passwords do not match';
    return null;
  }

  String? _validateUsername(String? value) {
    final error = _validateRequired(value, 'Username');
    if (error != null) return error;
    if (!RegExp(r'^[a-zA-Z0-9_]{4,20}$').hasMatch(value!.trim())) {
      return '4–20 chars: letters, numbers, underscore only';
    }
    return null;
  }


  String? _validateGender(String? value) {
    if (value == null) return 'Please select your gender';
    return null;
  }
  Future<void> _registerPatient() async {
    setState(() => _photoError = _photo == null ? 'Please upload a photo' : null);

    if (_photoError != null) {
      _showSnack(_photoError!);
      return;
    }

    if (!_formKey.currentState!.validate()) {
      _showSnack('Please fix the errors in the form');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString('url') ?? 'http://your-default-url.com';

      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/myapp/register_patient/'));

      request.fields.addAll({
        'Firstname': firstnameController.text.trim(),
        'Lastname': lastnameController.text.trim(),
        'Gender': _selectedGender!,
        'Phoneno': phonenoController.text.trim(),
        'Dob': dobController.text.trim(),
        'Email': emailController.text.trim(),
        'proofidtype': proofTypeController.text.trim(),
        'proofid_num': proofNumController.text.trim(),
        'username': usernameController.text.trim(),
        'password': passwordController.text,
      });

      if (_photo != null) {
        request.files.add(await http.MultipartFile.fromPath('photo', _photo!.path));
      }

      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();
      final data = json.decode(responseBody);

      if (data['success'] == true) {
        _showSnack('Registration successful!', error: false);
        if (mounted) Navigator.pop(context);
      } else {
        _showSnack(data['message'] ?? 'Registration failed');
      }
    } catch (e) {
      _showSnack('Network error. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    firstnameController.dispose();
    lastnameController.dispose();
    phonenoController.dispose();
    dobController.dispose();
    emailController.dispose();
    proofTypeController.dispose();
    proofNumController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.grey),
      filled: true,
      fillColor: Colors.grey[50],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.blue, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Registration'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Photo Upload Section
              GestureDetector(
                onTap: _pickPhoto,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey.shade200,
                      backgroundImage: _photo != null ? FileImage(_photo!) : null,
                      child: _photo == null
                          ? const Icon(Icons.camera_alt, size: 50, color: Colors.grey)
                          : null,
                    ),
                    if (_photo == null)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.blue,
                          child: const Icon(Icons.add, color: Colors.white, size: 20),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap to upload photo *',
                style: TextStyle(color: _photoError != null ? Colors.red : Colors.grey[600]),
              ),
              if (_photoError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(_photoError!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                ),
              const SizedBox(height: 24),

              // Form Fields
              TextFormField(
                controller: firstnameController,
                decoration: _inputDecoration('First Name *'),
                validator: _validateName,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: lastnameController,
                decoration: _inputDecoration('Last Name *'),
                validator: _validateName,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _selectedGender,
                decoration: _inputDecoration('Gender *'),
                items: ['Male', 'Female', 'Other']
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (val) => setState(() => _selectedGender = val),
                validator: (val) => val == null ? 'Please select gender' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: phonenoController,
                decoration: _inputDecoration('Phone Number *'),
                keyboardType: TextInputType.phone,
                validator: _validatePhone,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: dobController,
                decoration: _inputDecoration('Date of Birth *'),
                readOnly: true,
                onTap: _pickDOB,
                validator: _validateDOB,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: emailController,
                decoration: _inputDecoration('Email *'),
                keyboardType: TextInputType.emailAddress,
                validator: _validateEmail,
              ),
              const SizedBox(height: 16),


              // Username & Password
              TextFormField(
                controller: usernameController,
                decoration: _inputDecoration('Username *'),
                validator: _validateUsername,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: passwordController,
                decoration: _inputDecoration('Password *'),
                obscureText: true,
                validator: _validatePassword,
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _registerPatient,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Register', style: TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}