import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'feedback.dart';
import 'login_page.dart';

class AccountPage extends StatefulWidget {
  final String name;
  final String goal;
  final String experience;

  const AccountPage({
    super.key,
    required this.name,
    required this.goal,
    required this.experience,
  });

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  late String _name;
  final int _age = 22;
  final String _gender = "Male";
  final String _language = "English";
  int _workoutTime = 30;
  int _restTime = 60;
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _name = widget.name;
    _nameController.text = _name;
  }

  Future<void> _editNameDialog() async {
    return showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Edit Name',
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600, color: Colors.white)),
          content: TextField(
            controller: _nameController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Name',
              labelStyle: const TextStyle(color: Colors.white70),
              border: const OutlineInputBorder(),
              enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white38),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel',
                  style: GoogleFonts.poppins(color: Colors.white70)),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() => _name = _nameController.text.trim());
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
              child: Text('Save',
                  style: GoogleFonts.poppins(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _launchMail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'vishalkhanal321@gmail.com',
      query: 'subject=Fithub App Feedback',
    );
    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not launch email client.")),
      );
    }
  }

  Future<void> _logoutUser() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String title,
    required String trailing,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      leading: Icon(icon, color: Colors.white70),
      title: Text(title,
          style: GoogleFonts.poppins(color: Colors.white70)),
      trailing: Text(trailing,
          style: GoogleFonts.poppins(
              fontWeight: FontWeight.w500, color: Colors.white70)),
    );
  }

  Widget _buildDropdown({
    required String label,
    required int value,
    required int min,
    required int max,
    required String unit,
    required ValueChanged<int> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 16, color: Colors.white70)),
          DropdownButton<int>(
            value: value,
            dropdownColor: Colors.grey[900],
            style: GoogleFonts.poppins(color: Colors.white70),
            items: [
              for (int i = min; i <= max; i += 5)
                DropdownMenuItem(
                  value: i,
                  child: Text('$i $unit',
                      style: GoogleFonts.poppins(color: Colors.white70)),
                ),
            ],
            onChanged: (val) => onChanged(val!),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required Widget child,
  }) {
    return Card(
      color: Colors.grey[900],
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final initials = _name.isNotEmpty
        ? _name.trim().split(' ').map((e) => e[0]).take(2).join()
        : "U";

    return Scaffold(
      appBar: AppBar(
        title: Text('Account',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.deepPurple,
      ),
      backgroundColor: Colors.grey[850],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              color: Colors.grey[900],
              elevation: 3,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.deepPurple,
                      child: Text(
                        initials.toUpperCase(),
                        style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_name,
                              style: GoogleFonts.poppins(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white)),
                          Text("Goal: ${widget.goal}",
                              style: GoogleFonts.poppins(
                                  fontSize: 14, color: Colors.white70)),
                          Text("Experience: ${widget.experience}",
                              style: GoogleFonts.poppins(
                                  fontSize: 14, color: Colors.white70)),
                        ],
                      ),
                    ),
                    IconButton(
                        icon: const Icon(Icons.edit, color: Colors.deepPurple),
                        onPressed: _editNameDialog),
                  ],
                ),
              ),
            ),
            _sectionCard(
              title: "Personal Details",
              child: Column(
                children: [
                  _infoTile(
                      icon: Icons.cake,
                      title: "Age",
                      trailing: "$_age years"),
                  _infoTile(icon: Icons.male, title: "Gender", trailing: _gender),
                  _infoTile(
                      icon: Icons.language,
                      title: "Language",
                      trailing: _language),
                ],
              ),
            ),
            _sectionCard(
              title: "Workout Settings",
              child: Column(
                children: [
                  _buildDropdown(
                    label: "Workout Time",
                    value: _workoutTime,
                    min: 10,
                    max: 120,
                    unit: "min",
                    onChanged: (val) => setState(() => _workoutTime = val),
                  ),
                  _buildDropdown(
                    label: "Rest Time",
                    value: _restTime,
                    min: 10,
                    max: 180,
                    unit: "sec",
                    onChanged: (val) => setState(() => _restTime = val),
                  ),
                ],
              ),
            ),
            _sectionCard(
              title: "Support",
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.feedback, color: Colors.deepPurple),
                    title: Text("Feedback & Correction",
                        style: GoogleFonts.poppins(color: Colors.white70)),
                    trailing: const Icon(Icons.chevron_right, color: Colors.white70),
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const FeedbackCorrectionPage())),
                  ),
                  ListTile(
                    leading: const Icon(Icons.mail_outline, color: Colors.deepPurple),
                    title: Text("Contact Us",
                        style: GoogleFonts.poppins(color: Colors.white70)),
                    trailing: const Icon(Icons.chevron_right, color: Colors.white70),
                    onTap: _launchMail,
                  ),
                  ListTile(
                    leading: const Icon(Icons.description_outlined, color: Colors.deepPurple),
                    title: Text("Terms & Conditions",
                        style: GoogleFonts.poppins(color: Colors.white70)),
                    trailing: const Icon(Icons.chevron_right, color: Colors.white70),
                    onTap: () => showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: Colors.grey[900],
                        title: Text("Terms & Conditions",
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                        content: Text(
                          "By using Fithub, you agree to use the app responsibly. We do not share your data and value your privacy.",
                          style: GoogleFonts.poppins(color: Colors.white70),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text("Close",
                                style: GoogleFonts.poppins(
                                    color: Colors.deepPurple)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: _logoutUser,
              icon: const Icon(Icons.logout),
              label: Text("Logout",
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
