import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/app_textfield.dart';
import '../../widgets/app_button.dart';
import '../../providers/profile_provider.dart';
import '../../providers/auth_provider.dart';
import 'package:intl/intl.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  String selectedDistrict = 'Blantyre';

  final List<String> districts = [
    'Blantyre',
    'Lilongwe',
    'Zomba',
    'Mzuzu',
  ];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    final data = await ref.read(profileServiceProvider).getProfile(user.uid);

    if (data != null) {
      usernameController.text = data['username'] ?? '';
      dobController.text = data['dateOfBirth'] ?? '';
      selectedDistrict = data['district'] ?? 'Blantyre';
    }

    setState(() => isLoading = false);
  }

  void pickDateOfBirth() async {
    DateTime initialDate = DateTime.now().subtract(const Duration(days: 365 * 18));
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: dobController.text.isNotEmpty
          ? DateTime.tryParse(dobController.text) ?? initialDate
          : initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: ThemeData.dark(),
        child: child!,
      ),
    );

    if (pickedDate != null) {
      String formattedDate = DateFormat('yyyy-MM-dd').format(pickedDate);
      setState(() {
        dobController.text = formattedDate;
      });
    }
  }

  void saveProfile() async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    await ref.read(profileServiceProvider).setProfile(
      uid: user.uid,
      username: usernameController.text.trim(),
      dateOfBirth: dobController.text.trim(),
      district: selectedDistrict,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Your Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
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
              readOnly: true,
              onTap: pickDateOfBirth,
              textColor: Colors.white,
              fillColor: Colors.grey[900]!,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: selectedDistrict,
              items: districts
                  .map((d) => DropdownMenuItem(
                value: d,
                child: Text(
                  d,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => selectedDistrict = value);
              },
              dropdownColor: Colors.grey[900],
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey[900],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'Save Changes',
              onPressed: saveProfile,
              backgroundColor: Colors.white,
              textColor: Colors.black,
            ),
          ],
        ),
      ),
    );
  }
}
