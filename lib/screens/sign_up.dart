import 'dart:async';
import 'dart:io'; // Needed for File
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // 💡 New package for image picking
import 'package:chat/screens/log_in.dart'; // ✅ make sure this path is correct

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _userIdController = TextEditingController();
  final _passwordController = TextEditingController();

  // 💡 New variable to store the picked image file
  File? _pickedFile;

  bool _obscurePassword = true;
  bool _isLoading = false;

  // Animated background colors
  List<List<Color>> _gradients = [
    [const Color(0xFFff9a9e), const Color(0xFFfad0c4)],
    [const Color(0xFFa18cd1), const Color(0xFFfbc2eb)],
    [const Color(0xFFf6d365), const Color(0xFFfda085)],
    [const Color(0xFF84fab0), const Color(0xFF8fd3f4)],
    [const Color(0xFFcfd9df), const Color(0xFFe2ebf0)],
  ];
  int _current = 0;
  Duration _bgDuration = const Duration(seconds: 4);
  Timer? _bgTimer;

  String _imageSeed = '1';

  @override
  void initState() {
    super.initState();
    _bgTimer = Timer.periodic(_bgDuration, (_) => _nextGradient());
  }

  @override
  void dispose() {
    _bgTimer?.cancel();
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _userIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _nextGradient() {
    setState(() {
      _current = (_current + 1) % _gradients.length;
    });
  }

  void _randomizeImage() {
    setState(() {
      _imageSeed = (Random().nextInt(1000)).toString();
      _pickedFile = null; // Clear picked file when randomizing network image
    });
  }

  // 💡 Function to handle picking an image from the camera or gallery
  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(source: source, imageQuality: 70);

    if (pickedImage != null) {
      setState(() {
        _pickedFile = File(pickedImage.path);
      });
    }
  }

  // 💡 Function to show the bottom sheet for image source selection
  void _showImageSourcePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
      ),
      builder: (BuildContext context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Select Profile Picture',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Photo Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            if (_pickedFile != null)
              ListTile(
                leading: const Icon(Icons.refresh, color: Colors.red),
                title: const Text('Use Random Network Image'),
                onTap: () {
                  Navigator.pop(context);
                  _randomizeImage();
                },
              ),
            const SizedBox(height: 10),
          ],
        );
      },
    );
  }

  // ✅ Simple navigation only (no Firebase)
  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      // 💡 Accessing the picked file path if needed:
      // print('Picked File Path: ${_pickedFile?.path}');

      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 1));
      setState(() => _isLoading = false);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradient = _gradients[_current];

    // Determine the image provider based on whether a file has been picked
    ImageProvider avatarProvider;
    if (_pickedFile != null) {
      // Use FileImage if an image has been picked from gallery/camera
      avatarProvider = FileImage(_pickedFile!);
    } else {
      // Fallback to NetworkImage if no file is picked
      avatarProvider = NetworkImage(
          'https://picsum.photos/seed/$_imageSeed/200');
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AnimatedContainer(
        duration: _bgDuration,
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                          blurRadius: 10,
                          color: Colors.black26,
                          offset: Offset(0, 2))
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Join us — it\'s quick and easy',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 28),

                Container(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Card(
                    elevation: 20,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    color: Colors.white.withOpacity(0.95),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 💡 Updated GestureDetector to show picker
                          GestureDetector(
                            onTap: _showImageSourcePicker,
                            child: Stack(
                              children: [
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 600),
                                  transitionBuilder:
                                      (child, animation) => ScaleTransition(
                                    scale: animation,
                                    child: child,
                                  ),
                                  child: CircleAvatar(
                                    key: ValueKey(_pickedFile != null ? 'file' : _imageSeed),
                                    radius: 44,
                                    backgroundImage: avatarProvider, // Use dynamic provider
                                    backgroundColor: Colors.grey[200],
                                  ),
                                ),
                                const Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: CircleAvatar(
                                    radius: 14,
                                    backgroundColor: Colors.white,
                                    child: Icon(
                                      Icons.camera_alt,
                                      size: 16,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                _buildField(
                                    'Full name', Icons.person, _nameController),
                                const SizedBox(height: 12),
                                _buildField('Mobile number', Icons.phone,
                                    _mobileController,
                                    keyboard: TextInputType.phone,
                                    validator: _validatePhone),
                                const SizedBox(height: 12),
                                _buildField('Email', Icons.email,
                                    _emailController,
                                    keyboard: TextInputType.emailAddress,
                                    validator: _validateEmail),
                                const SizedBox(height: 12),
                                _buildField('User ID', Icons.account_circle,
                                    _userIdController,
                                    validator: _validateUserId),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  decoration:
                                      _buildDecoration('Password', Icons.lock)
                                          .copyWith(
                                    suffixIcon: IconButton(
                                      icon: Icon(_obscurePassword
                                          ? Icons.visibility_off
                                          : Icons.visibility),
                                      onPressed: () => setState(() =>
                                          _obscurePassword = !_obscurePassword),
                                    ),
                                  ),
                                  validator: _validatePassword,
                                ),
                                const SizedBox(height: 18),

                                // ✅ Signup Button
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.easeInOut,
                                  width: double.infinity,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    gradient: LinearGradient(
                                      colors: [
                                        gradient[0].withOpacity(0.95),
                                        gradient[1].withOpacity(0.95)
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.15),
                                        blurRadius: 12,
                                        offset: const Offset(0, 6),
                                      )
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: _isLoading ? null : _submit,
                                      borderRadius: BorderRadius.circular(12),
                                      child: Center(
                                        child: _isLoading
                                            ? const SizedBox(
                                                height: 24,
                                                width: 24,
                                                child:
                                                    CircularProgressIndicator(
                                                  color: Colors.white,
                                                  strokeWidth: 2.5,
                                                ),
                                              )
                                            : const Text(
                                                'Sign up',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text('Already have an account?',
                                        style:
                                            TextStyle(color: Colors.black54)),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      child: const Text('Log in'),
                                    )
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),
                const Text('Beautiful animated signup screen',
                    style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // === Helper Widgets ===
  Widget _buildField(String hint, IconData icon, TextEditingController controller,
      {TextInputType keyboard = TextInputType.text,
      String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      textInputAction: TextInputAction.next,
      keyboardType: keyboard,
      decoration: _buildDecoration(hint, icon),
      validator: validator ??
          (v) {
            if (v == null || v.trim().isEmpty) return 'Enter $hint';
            return null;
          },
    );
  }

  InputDecoration _buildDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    );
  }

  // === Validators ===
  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'Enter email';
    if (!RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$")
        .hasMatch(v.trim())) return 'Enter valid email';
    return null;
  }

  String? _validatePhone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Enter mobile number';
    if (!RegExp(r'^\d{10}$').hasMatch(v.trim()))
      return 'Enter valid 10-digit number';
    return null;
  }

  String? _validateUserId(String? v) {
    if (v == null || v.trim().isEmpty) return 'Choose a user id';
    if (v.trim().length < 4) return 'User ID must be at least 4 characters';
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(v.trim()))
      return 'Only letters, numbers, and underscore allowed';
    return null;
  }

  String? _validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'Enter password';
    if (v.length < 6) return 'Minimum 6 characters';
    if (!RegExp(r'[A-Z]').hasMatch(v))
      return 'Include at least one uppercase letter';
    if (!RegExp(r'[0-9]').hasMatch(v)) return 'Include at least one number';
    return null;
  }
}