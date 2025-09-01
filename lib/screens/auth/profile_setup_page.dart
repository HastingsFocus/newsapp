import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/app_textfield.dart';
import '../../widgets/app_button.dart';
import '../../providers/profile_provider.dart';
import '../../providers/auth_provider.dart';
import '../../routes/app_routes.dart';
import 'package:intl/intl.dart';

class ProfileSetupPage extends ConsumerStatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  ConsumerState<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends ConsumerState<ProfileSetupPage> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  String selectedDistrict = 'Blantyre';

  final List<String> districts = [
    'Blantyre',
    'Lilongwe',
    'Zomba',
    'Mzuzu',
  ];

  void submitProfile() async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    await ref.read(profileServiceProvider).setProfile(
      uid: user.uid,
      username: usernameController.text.trim(),
      dateOfBirth: dobController.text.trim(),
      district: selectedDistrict,
    );

    Navigator.pushReplacementNamed(context, AppRoutes.home);
  }

  void pickDateOfBirth() async {
    DateTime initialDate = DateTime.now().subtract(const Duration(days: 365 * 18));
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: dobController.text.isNotEmpty
          ? DateTime.parse(dobController.text)
          : initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: ThemeData.dark(),
        child: child!,
      ),
    );

    if (pickedDate != null) {
      dobController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Set Up Profile', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            AppTextField(
              controller: usernameController,
              hintText: 'Username',
              textColor: Colors.white,
              fillColor: Colors.grey[900]!,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: dobController,
              hintText: 'Date of Birth',
              textColor: Colors.white,
              fillColor: Colors.grey[900]!,
              readOnly: true,
              onTap: pickDateOfBirth,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: selectedDistrict,
              items: districts
                  .map((d) => DropdownMenuItem(
                  value: d,
                  child: Text(d,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold))))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => selectedDistrict = value);
              },
              dropdownColor: Colors.grey[900],
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey[900]!,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'Save Profile',
              onPressed: submitProfile,
              backgroundColor: Colors.white,
              textColor: Colors.black,
            ),
          ],
        ),
      ),
    );
  }
}
