import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timevalut/state/auth_cubit.dart';
import 'package:timevalut/state/auth_state.dart';
import 'package:timevalut/theme/CustomColors.dart';
import 'package:timevalut/utils/SnackBar.dart';
import 'package:timevalut/widgets/CustomButton.dart';
import 'package:timevalut/widgets/ImageUpload.dart';

class UpdateProfile extends StatefulWidget {
  final String userName;
  final int age;
  final String bio;
  final File? profilePic;

  const UpdateProfile({
    super.key,
    required this.userName,
    required this.age,
    required this.bio,
    this.profilePic,
  });

  @override
  State<UpdateProfile> createState() => _UpdateProfileState();
}

class _UpdateProfileState extends State<UpdateProfile> {
  late TextEditingController nameController;
  late TextEditingController ageController;
  late TextEditingController bioController;
  final formKey = GlobalKey<FormState>();
  File? selectedImage;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with existing user data
    nameController = TextEditingController(text: widget.userName);
    ageController = TextEditingController(text: widget.age.toString());
    bioController = TextEditingController(text: widget.bio);
    selectedImage = widget.profilePic;
  }

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    bioController.dispose();
    super.dispose();
  }

  void updateProfile() {
    if (formKey.currentState!.validate()) {
      final parsedAge = int.tryParse(ageController.text.trim());

      if (parsedAge == null) {
        showSnackBar("Please enter a valid age", context);
        return;
      }

      context.read<AuthCubit>().updateProfile(
        userName: nameController.text.trim(),
        age: parsedAge, // <-- Send as int, not string
        bio: bioController.text,
        profilePic: selectedImage,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Customcolors.white,
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthUserInfoLoaded) {
            Navigator.pop(context, true);
          } else if (state is AuthError) {
            showSnackBar(state.error, context);
          }
        },
        builder: (context, state) {
          if (state is AuthLoading) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(15.0),
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    "Update Your Profile",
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

                  // Age
                  TextFormField(
                    controller: ageController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(hintText: "Age"),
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

                  // Image Upload
                  ImageUploadWidget(
                    label: 'Profile Picture',
                    hint: 'Upload your photo',
                    width: double.infinity,
                    height: 200,
                    allowedExtensions: ['jpg', 'jpeg', 'png'],
                    onImageSelected: (file) {
                      setState(() {
                        selectedImage = file;
                      });
                    },
                  ),
                  const SizedBox(height: 20),

                  // Update Button
                  Custombutton(
                    onPressed: updateProfile,
                    borderRedius: 10,
                    text: "Update",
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
