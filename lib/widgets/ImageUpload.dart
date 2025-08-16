import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class ImageUploadWidget extends StatefulWidget {
  final Function(File?)? onImageSelected;
  final String? initialImagePath;
  final double width;
  final double height;
  final String label;
  final String hint;
  final List<String> allowedExtensions;

  const ImageUploadWidget({
    super.key,
    this.onImageSelected,
    this.initialImagePath,
    this.width = double.infinity,
    this.height = 200,
    this.label = 'Upload Image',
    this.hint = 'Tap to select or drag & drop an image',
    this.allowedExtensions = const ['jpg', 'jpeg', 'png', 'gif'],
  });

  @override
  State<ImageUploadWidget> createState() => _ImageUploadWidgetState();
}

class _ImageUploadWidgetState extends State<ImageUploadWidget>
    with SingleTickerProviderStateMixin {
  File? selectedImage;
  Uint8List? imageBytes;
  bool isDragOver = false;
  bool isUploading = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.initialImagePath != null) {
      selectedImage = File(widget.initialImagePath!);
      _loadImageBytes();
    }

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadImageBytes() async {
    if (selectedImage != null && selectedImage!.existsSync()) {
      try {
        final bytes = await selectedImage!.readAsBytes();
        if (mounted) {
          setState(() {
            imageBytes = bytes;
          });
        }
      } catch (e) {
        print('Error loading image bytes: $e');
        if (mounted) {
          _showErrorDialog('Failed to load image: $e');
        }
      }
    }
  }

  Future<void> _pickImage() async {
    try {
      setState(() {
        isUploading = true;
      });

      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 90,
      );

      if (image != null) {
        final file = File(image.path);

        // Validate file extension
        final extension = image.path.split('.').last.toLowerCase();
        if (!widget.allowedExtensions.contains(extension)) {
          setState(() {
            isUploading = false;
          });
          _showErrorDialog(
            'File type not supported. Allowed types: ${widget.allowedExtensions.join(', ')}',
          );
          return;
        }

        // Validate file exists
        if (!await file.exists()) {
          setState(() {
            isUploading = false;
          });
          _showErrorDialog('Selected file does not exist');
          return;
        }

        final bytes = await file.readAsBytes();

        if (mounted) {
          setState(() {
            selectedImage = file;
            imageBytes = bytes;
            isUploading = false;
          });

          widget.onImageSelected?.call(selectedImage);
        }
      } else {
        if (mounted) {
          setState(() {
            isUploading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isUploading = false;
        });
        _showErrorDialog('Failed to pick image: $e');
      }
    }
  }

  Future<void> _takePhoto() async {
    try {
      setState(() {
        isUploading = true;
      });

      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 90,
      );

      if (image != null) {
        final file = File(image.path);
        final bytes = await file.readAsBytes();

        if (mounted) {
          setState(() {
            selectedImage = file;
            imageBytes = bytes;
            isUploading = false;
          });

          widget.onImageSelected?.call(selectedImage);
        }
      } else {
        if (mounted) {
          setState(() {
            isUploading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isUploading = false;
        });
        _showErrorDialog('Failed to take photo: $e');
      }
    }
  }

  void _removeImage() {
    setState(() {
      selectedImage = null;
      imageBytes = null;
    });

    widget.onImageSelected?.call(null);
    HapticFeedback.lightImpact();
  }

  void _showImagePickerDialog() {
    if (isUploading) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'Select ${widget.label}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _buildOptionButton(
                          icon: Icons.photo_library_rounded,
                          label: 'Gallery',
                          color: Colors.blue,
                          onTap: () {
                            Navigator.pop(context);
                            _pickImage();
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildOptionButton(
                          icon: Icons.camera_alt_rounded,
                          label: 'Camera',
                          color: Colors.green,
                          onTap: () {
                            Navigator.pop(context);
                            _takePhoto();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          border: Border.all(color: color.withOpacity(0.3), width: 1.5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showErrorDialog(String message) {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red.shade600),
            const SizedBox(width: 8),
            const Text('Error'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: TextStyle(color: Colors.blue.shade600)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Icon(
                Icons.image_rounded,
                size: 22,
                color: selectedImage != null
                    ? Colors.green.shade600
                    : Colors.grey.shade600,
              ),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: selectedImage != null
                      ? Colors.green.shade700
                      : Colors.grey.shade700,
                ),
              ),
              if (selectedImage != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Selected',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.green.shade700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

        // Upload Area
        AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: widget.width,
                height: widget.height,
                decoration: BoxDecoration(
                  color: selectedImage != null
                      ? Colors.white
                      : isDragOver
                      ? Colors.blue.shade50
                      : Colors.grey.shade50,
                  border: Border.all(
                    color: selectedImage != null
                        ? Colors.green.shade400
                        : isDragOver
                        ? Colors.blue.shade400
                        : Colors.grey.shade300,
                    width: selectedImage != null ? 2.5 : 2,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: selectedImage != null
                          ? Colors.green.withOpacity(0.1)
                          : Colors.black.withOpacity(0.05),
                      blurRadius: selectedImage != null ? 12 : 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: selectedImage != null
                    ? _buildImagePreview()
                    : _buildUploadArea(),
              ),
            );
          },
        ),

        // File info
        if (selectedImage != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.shade200, width: 1.5),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.green.shade600,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 16),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Image uploaded successfully',
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        'Ready to use in your profile',
                        style: TextStyle(
                          color: Colors.green.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: _showImagePickerDialog,
                      icon: Icon(Icons.edit, color: Colors.blue.shade600),
                      tooltip: 'Change Image',
                    ),
                    IconButton(
                      onPressed: _removeImage,
                      icon: Icon(Icons.delete, color: Colors.red.shade600),
                      tooltip: 'Remove Image',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildUploadArea() {
    return InkWell(
      onTap: isUploading ? null : _showImagePickerDialog,
      onHover: (hovering) {
        if (!isUploading) {
          setState(() {
            isDragOver = hovering;
          });
          if (hovering) {
            _animationController.forward();
          } else {
            _animationController.reverse();
          }
        }
      },
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: isUploading
            ? _buildUploadingState()
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDragOver
                          ? Colors.blue.shade100
                          : Colors.grey.shade200,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.cloud_upload_rounded,
                      size: 48,
                      color: isDragOver
                          ? Colors.blue.shade600
                          : Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    widget.hint,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDragOver
                          ? Colors.blue.shade700
                          : Colors.grey.shade600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Supports: ${widget.allowedExtensions.join(', ').toUpperCase()}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildUploadingState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 48,
          height: 48,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade600),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Uploading...',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.blue.shade700,
          ),
        ),
        Text(
          'Please wait',
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildImagePreview() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        children: [
          // Image Preview
          SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: imageBytes != null
                ? Image.memory(
                    imageBytes!,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.high,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade200,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 48,
                              color: Colors.red.shade400,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Failed to load image',
                              style: TextStyle(
                                color: Colors.red.shade600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  )
                : selectedImage != null && selectedImage!.existsSync()
                ? Image.file(
                    selectedImage!,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.high,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade200,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 48,
                              color: Colors.red.shade400,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Failed to load image',
                              style: TextStyle(
                                color: Colors.red.shade600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  )
                : Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.blue.shade300, Colors.purple.shade400],
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_rounded,
                            size: 48,
                            color: Colors.white,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Image Preview',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'High Quality Display',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),

          // Success indicator
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.shade600.withOpacity(0.95),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
