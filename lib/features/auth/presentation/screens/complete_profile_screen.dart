import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bustracker/core/theme/app_theme.dart';
import 'package:bustracker/core/widgets/glassmorphic_container.dart';
import 'package:bustracker/features/auth/domain/entities/user.dart';
import 'package:bustracker/features/auth/presentation/providers/auth_providers.dart';
import 'package:bustracker/core/errors/app_exception.dart';

/// Screen shown when a user logs in but is missing required profile fields.
/// - For drivers: vehicle details, license number, display name.
/// - For passengers/admin: just display name and optional fields.
class CompleteProfileScreen extends ConsumerStatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  ConsumerState<CompleteProfileScreen> createState() =>
      _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends ConsumerState<CompleteProfileScreen> {
  final _nameController = TextEditingController();
  final _licenseController = TextEditingController();
  final _mobileController = TextEditingController();
  final _ageController = TextEditingController();
  final _busNameController = TextEditingController();
  final _busNumberController = TextEditingController();
  final _seatCapacityController = TextEditingController(text: '40');
  String _busType = 'others';
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _licenseController.dispose();
    _mobileController.dispose();
    _ageController.dispose();
    _busNameController.dispose();
    _busNumberController.dispose();
    _seatCapacityController.dispose();
    super.dispose();
  }

  bool get _isDriver =>
      ref.read(currentUserProvider)?.role == UserRole.driver;

  Future<void> _saveProfile() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name')),
      );
      return;
    }

    if (_isDriver &&
        (_busNameController.text.trim().isEmpty ||
            _busNumberController.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required bus details')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final firestore = FirebaseFirestore.instance;

      // Common user update fields
      final Map<String, dynamic> userUpdate = {
        'displayName': _nameController.text.trim(),
        'mobileNumber': _mobileController.text.trim(),
        if (_ageController.text.trim().isNotEmpty)
          'age': int.tryParse(_ageController.text.trim()),
        'profileComplete': true,
      };

      // Driver-specific fields
      if (_isDriver) {
        final vehicleId = user.vehicleId ?? 'vehicle_${user.uid}';
        userUpdate['licenseNumber'] = _licenseController.text.trim();
        userUpdate['vehicleId'] = vehicleId;

        // Create or update vehicle doc
        await firestore.collection('vehicles').doc(vehicleId).set({
          'vehicleId': vehicleId,
          'driverId': user.uid,
          'busName': _busNameController.text.trim(),
          'busNumber': _busNumberController.text.trim(),
          'busType': _busType,
          'seatCapacity':
              int.tryParse(_seatCapacityController.text) ?? 40,
          'isActive': false,
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      // Update user doc
      await firestore
          .collection('users')
          .doc(user.uid)
          .update(userUpdate);

      // Invalidate auth state to trigger re-read from Firestore
      ref.invalidate(authStateProvider);
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(friendlyErrorMessage(e))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final isDriver = _isDriver;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0A0E1A),
                  Color(0xFF2D1B69),
                  Color(0xFF4F46E5),
                ],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.person_add_alt_1,
                        size: 64, color: primaryColor),
                    const SizedBox(height: 16),
                    const Text(
                      'Complete Your Profile',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isDriver
                          ? 'Please fill in your details to continue as a driver.'
                          : 'Please fill in your details to continue.',
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    GlassmorphicContainer(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            isDriver ? 'Driver Details' : 'Your Details',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _textField(_nameController, 'Full Name *',
                              Icons.person),
                          if (isDriver) ...[
                            const SizedBox(height: 12),
                            _textField(_licenseController, 'License Number',
                                Icons.badge),
                          ],
                          const SizedBox(height: 12),
                          _textField(_mobileController, 'Mobile Number',
                              Icons.phone,
                              keyboardType: TextInputType.phone),
                          const SizedBox(height: 12),
                          _textField(_ageController, 'Age', Icons.cake,
                              keyboardType: TextInputType.number),
                          if (isDriver) ...[
                            const SizedBox(height: 24),
                            const Text(
                              'Bus Details',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _textField(_busNameController,
                                'Bus Name / Route *', Icons.directions_bus),
                            const SizedBox(height: 12),
                            _textField(_busNumberController,
                                'Bus License Plate *', Icons.pin),
                            const SizedBox(height: 12),
                            _textField(
                              _seatCapacityController,
                              'Seat Capacity',
                              Icons.event_seat,
                              keyboardType: TextInputType.number,
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _busType,
                              dropdownColor: AppTheme.darkCard,
                              style: const TextStyle(color: Colors.white),
                              items: const [
                                DropdownMenuItem(
                                    value: 'government',
                                    child: Text('Government')),
                                DropdownMenuItem(
                                    value: 'tourist',
                                    child: Text('Tourist Bus')),
                                DropdownMenuItem(
                                    value: 'private',
                                    child: Text('Private')),
                                DropdownMenuItem(
                                    value: 'school',
                                    child: Text('School Bus')),
                                DropdownMenuItem(
                                    value: 'college',
                                    child: Text('College Bus')),
                                DropdownMenuItem(
                                    value: 'staff',
                                    child: Text('Staff Bus')),
                                DropdownMenuItem(
                                    value: 'others',
                                    child: Text('Others')),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _busType = val);
                                }
                              },
                              decoration: InputDecoration(
                                hintText: 'Bus Type',
                                hintStyle: TextStyle(
                                    color: Colors.white
                                        .withValues(alpha: 0.6)),
                                filled: true,
                                fillColor:
                                    Colors.black.withValues(alpha: 0.2),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                prefixIcon: Icon(Icons.category,
                                    color: primaryColor),
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: _isLoading ? null : _saveProfile,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                        color: Colors.white),
                                  )
                                : const Text(
                                    'Save & Continue',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton.icon(
                      onPressed: () {
                        ref.read(authRepositoryProvider).signOut();
                      },
                      icon: const Icon(Icons.logout, color: Colors.white38),
                      label: const Text('Sign Out',
                          style: TextStyle(color: Colors.white38)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _textField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        prefixIcon:
            Icon(icon, color: Theme.of(context).colorScheme.primary),
        filled: true,
        fillColor: Colors.black.withValues(alpha: 0.2),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
