import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _supabase = Supabase.instance.client;
  final _nameController = TextEditingController();
  final _meterNumberController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _addressController = TextEditingController();
  bool isLoading = false;
  String? _avatarUrl;

  Future<void> _loadProfileInformation() async {
    setState(() {
      isLoading = true;
    });
    try {
      if (mounted) {
        final user = _supabase.auth.currentUser!;

        final data = await _supabase
            .from('profiles')
            .select()
            .eq('id', user.id)
            .single();
        _nameController.text = data['full_name'] ?? "";
        _meterNumberController.text = data['meter_number'] ?? "";
        _phoneNumberController.text = data['phone'] ?? "";
        _addressController.text = data['address'] ?? "";
        _avatarUrl = data['avatar_url'];
      }
    } catch (e) {
      debugPrint("Note: No profile found for this user yet.");
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _updateProfileInformation() async {
    setState(() {
      isLoading = true;
    });

    try {
      final user = _supabase.auth.currentUser!;

      await _supabase.from('profiles').upsert({
        'id': user.id,
        'full_name': _nameController.text.trim(),
        'meter_number': _meterNumberController.text.trim(),
        'phone': _phoneNumberController.text.trim(),
        'address': _addressController.text.trim(),
        'avatar_url': _avatarUrl,
        'updated_at': DateTime.now().toIso8601String(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Information Successfully Updated'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error. Unable to update your informations. ${e.toString()}',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Padding _profileInformationBuilder({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();

    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );

    if (image == null) return;

    setState(() => isLoading = true);

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // --- THE CHANGE IS HERE ---
      // Read the image as bytes instead of using File(image.path)
      final imageBytes = await image.readAsBytes();
      final fileName = '${user.id}/profile_picture.png';

      // Upload using the bytes (Uint8List)
      await _supabase.storage
          .from('avatars')
          .uploadBinary(
            fileName,
            imageBytes,
            fileOptions: const FileOptions(
              contentType: 'image/png', // Explicitly set the type
              upsert: true,
            ),
          );
      // ---------------------------

      final String publicUrl = _supabase.storage
          .from('avatars')
          .getPublicUrl(fileName);

      setState(() {
        _avatarUrl = publicUrl;
      });

      await _updateProfileInformation();
    } catch (e) {
      debugPrint("Upload error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadProfileInformation();
  }

  @override
  void dispose() {
    _addressController.dispose();
    _meterNumberController.dispose();
    _nameController.dispose();
    _phoneNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text('Profile'),
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: Colors.blue,
          fontSize: 30,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: GestureDetector(
                  onTap: _pickAndUploadImage,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.blue, width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black,
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: _avatarUrl != null
                              ? Image.network(
                                  _avatarUrl!,
                                  width: 130,
                                  height: 130,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(
                                        Icons.person,
                                        size: 70,
                                        color: Colors.grey,
                                      ),
                                  loadingBuilder:
                                      (context, child, loadingProgress) {
                                        if (loadingProgress == null) {
                                          return child;
                                        }
                                        return SizedBox(
                                          width: 130,
                                          height: 130,
                                          child: const Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                        );
                                      },
                                )
                              : Container(
                                  width: 130,
                                  height: 130,
                                  color: Colors.blue[50],
                                  child: const Icon(
                                    Icons.add_a_photo_outlined,
                                    size: 50,
                                    color: Colors.blue,
                                  ),
                                ),
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: const Icon(
                          Icons.edit,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 10),

              _profileInformationBuilder(
                controller: _nameController,
                label: 'Full Name',
                icon: Icons.person_outlined,
              ),
              _profileInformationBuilder(
                controller: _meterNumberController,
                label: 'Meter Number',
                icon: Icons.electric_meter_outlined,
              ),
              _profileInformationBuilder(
                controller: _phoneNumberController,
                label: 'Phone Number',
                icon: Icons.phone_android,
              ),
              _profileInformationBuilder(
                controller: _addressController,
                label: 'Address',
                icon: Icons.home_outlined,
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: 250,
                height: 55,
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: FilledButton(
                          onPressed: _updateProfileInformation,
                          style: FilledButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            backgroundColor: Colors.blue,
                          ),
                          child: const Text(
                            'Update Profile',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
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
