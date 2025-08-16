import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timevalut/navigation.dart';
import 'package:timevalut/service/AuthService.dart';
import 'package:timevalut/service/LocationService.dart';
import 'package:timevalut/state/auth_cubit.dart';
import 'package:timevalut/state/auth_state.dart';
import 'package:timevalut/theme/CustomColors.dart';
import 'package:timevalut/utils/SnackBar.dart';
import 'package:timevalut/widgets/CustomButton.dart';
import 'package:timevalut/widgets/DropDown.dart';
import 'package:timevalut/widgets/ImageUpload.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final ageController = TextEditingController();
  final bioController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  String? selectGender;
  String? selectGenderPrefence;
  File? selectedImage;
  Map<String, dynamic>? locationData;

  LocationService locationService = LocationService();
  String locationButtonText = "Click Here to fetch location";
  final Authservice authservice = Authservice();
  void signup() async {
    if (formKey.currentState!.validate()) {
      context.read<AuthCubit>().signup(
        userName: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
        age: int.tryParse(ageController.text.toString()),
        bio: bioController.text,
        gender: selectGender,
        genderPreference: selectGenderPrefence,
        profilePic: selectedImage,
        location: locationData,
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    ageController.dispose();
    bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Customcolors.white,
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthSignUpSuccess) {
            showSnackBar(state.message, context);
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const NavigationB()),
            );
            print("successs");
          } else if (state is AuthError) {
            showSnackBar(state.error, context);
          }
        },
        builder: (context, state) {
          if (state is AuthLoading) {
            return Center(child: CircularProgressIndicator.adaptive());
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(15.0),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Create Your Account",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 20),

                  // Username
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(hintText: "User Name"),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Username cannot be empty";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),

                  // Email
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(hintText: "Email"),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Email cannot be empty";
                      }
                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                        return "Enter a valid email";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),

                  // Password
                  TextFormField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(hintText: "Password"),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Password cannot be empty";
                      }
                      if (value.length < 6) {
                        return "Password must be at least 6 characters";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),

                  // Age
                  TextFormField(
                    controller: ageController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      hintText: "Oops your age",
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Age is required";
                      }
                      int? age = int.tryParse(value);
                      if (age == null || age < 18) {
                        return "You must be at least 18 years old";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),

                  // Gender
                  GenderDropdown(
                    labeltext: "Your Gender",
                    initialValue: "Male",
                    onChanged: (val) {
                      selectGender = val;
                    },
                  ),
                  const SizedBox(height: 10),

                  // Gender Preference
                  GenderDropdown(
                    labeltext: "Gender Preference",
                    initialValue: "Male",
                    onChanged: (val) {
                      selectGenderPrefence = val;
                    },
                  ),
                  const SizedBox(height: 10),

                  // Bio
                  TextFormField(
                    controller: bioController,
                    maxLines: 5,
                    minLines: 3,
                    decoration: const InputDecoration(
                      labelText: "About You",
                      hintText: "Write a short bio...",
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Location Button
                  TextButton.icon(
                    onPressed: () async {
                      var data = await locationService.getCurrentLocation();
                      if (data["error"] != null) {
                        print("Location Error: ${data['error']}");
                      } else {
                        setState(() {
                          locationData = {
                            "latitude": data["latitude"],
                            "longitude": data["longitude"],
                            "city": data["city"],
                          };
                          locationButtonText = "✅ Done saving your location";
                        });
                      }
                    },
                    icon: const Icon(Icons.location_on, color: Colors.red),
                    label: Text(
                      locationButtonText,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  if (locationData == null)
                    const Text(
                      "Please fetch your location",
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),

                  // Image Upload
                  ImageUploadWidget(
                    label: 'Profile Picture',
                    hint: 'Upload your photo',
                    width: double.infinity,
                    height: 200,
                    allowedExtensions: ['jpg', 'jpeg', 'png'],
                    onImageSelected: (file) {
                      selectedImage = file;
                    },
                  ),
                  const SizedBox(height: 10),

                  // Sign Up Button
                  Custombutton(
                    onPressed: signup,
                    borderRedius: 10,
                    text: "Sign Up",
                    textColor: Customcolors.white,
                    size: ButtonSize.medium,
                    animationDuration: const Duration(milliseconds: 200),
                    enabled: true,
                    backgroundColor: Customcolors.black,
                    width: double.infinity,
                    height: 60,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
