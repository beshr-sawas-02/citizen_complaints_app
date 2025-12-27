import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../utils/image_service.dart';
import '../../controllers/create_complaint_controller.dart';
import '../../widgets/location_picker.dart';

class CreateComplaintView extends StatelessWidget {
  const CreateComplaintView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CreateComplaintController());

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: Column(
        children: [
          // Header
          _Header(),

          // Form Content
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    _SectionTitle(title: 'عنوان الشكوى'),
                    const SizedBox(height: 10),
                    _StyledTextField(
                      controller: controller.titleController,
                      hint: 'أدخل عنوان مختصر للشكوى',
                      icon: Icons.edit_rounded,
                      validator: controller.validateTitle,
                    ),

                    const SizedBox(height: 24),

                    // Category
                    _SectionTitle(title: 'تصنيف الشكوى'),
                    const SizedBox(height: 10),
                    _CategorySelector(controller: controller),

                    const SizedBox(height: 24),

                    // Priority
                    _SectionTitle(title: 'أولوية الشكوى'),
                    const SizedBox(height: 10),
                    _PrioritySelector(controller: controller),

                    const SizedBox(height: 24),

                    // Description
                    _SectionTitle(title: 'وصف الشكوى'),
                    const SizedBox(height: 10),
                    _StyledTextField(
                      controller: controller.descriptionController,
                      hint: 'اشرح تفاصيل شكواك بشكل واضح...',
                      icon: Icons.description_rounded,
                      maxLines: 5,
                      validator: controller.validateDescription,
                    ),

                    const SizedBox(height: 24),

                    // Location
                    _LocationSection(controller: controller),

                    const SizedBox(height: 24),

                    // Images
                    _ImagesSection(controller: controller),

                    const SizedBox(height: 32),

                    // Submit Button
                    _SubmitButton(controller: controller),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// HEADER
// ══════════════════════════════════════════════════════════════

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 10,
        left: 16,
        right: 20,
        bottom: 16,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Back Button
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              Get.back();
            },
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: Color(0xFF2D3436),
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Title
          const Expanded(
            child: Text(
              'شكوى جديدة',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2D3436),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// SECTION TITLE
// ══════════════════════════════════════════════════════════════

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;

  const _SectionTitle({required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF2D3436),
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
        ],
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════
// STYLED TEXT FIELD
// ══════════════════════════════════════════════════════════════

class _StyledTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final int maxLines;
  final String? Function(String?)? validator;

  const _StyledTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 14,
          color: Color(0xFF2D3436),
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 13,
            color: Colors.grey[400],
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(right: 12, left: 16),
            child: Icon(icon, color: Colors.grey[400], size: 22),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xFF2D3436),
              width: 1.5,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xFFE74C3C),
              width: 1,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// CATEGORY SELECTOR
// ══════════════════════════════════════════════════════════════

class _CategorySelector extends StatelessWidget {
  final CreateComplaintController controller;

  const _CategorySelector({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingCategories.value) {
        return Container(
          height: 56,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFF2D3436),
              ),
            ),
          ),
        );
      }

      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: DropdownButtonFormField(
          value: controller.selectedCategory.value,
          hint: Text(
            'اختر تصنيف الشكوى',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              color: Colors.grey[400],
            ),
          ),
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey[400]),
          decoration: InputDecoration(
            prefixIcon: Padding(
              padding: const EdgeInsets.only(right: 12, left: 16),
              child: Icon(Icons.category_rounded, color: Colors.grey[400], size: 22),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          items: controller.categories.map((category) {
            return DropdownMenuItem(
              value: category,
              child: Text(
                category.complaintItem,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  color: Color(0xFF2D3436),
                ),
              ),
            );
          }).toList(),
          onChanged: (value) => controller.setCategory(value),
        ),
      );
    });
  }
}

// ══════════════════════════════════════════════════════════════
// PRIORITY SELECTOR
// ══════════════════════════════════════════════════════════════

class _PrioritySelector extends StatelessWidget {
  final CreateComplaintController controller;

  const _PrioritySelector({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Row(
      children: controller.priorityOptions.map((option) {
        final isSelected = controller.selectedPriority.value == option['value'];
        final color = _getPriorityColor(option['value']!);

        return Expanded(
          child: GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              controller.setPriority(option['value']!);
            },
            child: Container(
              margin: EdgeInsets.only(
                left: option == controller.priorityOptions.last ? 0 : 8,
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: isSelected ? color : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? color : Colors.grey[200]!,
                  width: 1.5,
                ),
                boxShadow: isSelected
                    ? [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
                    : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white : color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    option['label']!,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : const Color(0xFF2D3436),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    ));
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'low': return const Color(0xFF27AE60);
      case 'medium': return const Color(0xFFF39C12);
      case 'high': return const Color(0xFFE74C3C);
      case 'urgent': return const Color(0xFF9B59B6);
      default: return const Color(0xFF95A5A6);
    }
  }
}

// ══════════════════════════════════════════════════════════════
// LOCATION SECTION
// ══════════════════════════════════════════════════════════════

class _LocationSection extends StatelessWidget {
  final CreateComplaintController controller;

  const _LocationSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const _SectionTitle(title: 'الموقع'),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'اختياري',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: () async {
                HapticFeedback.lightImpact();
                final result = await Get.to(() => const LocationPicker());
                if (result != null) {
                  controller.setLocation(
                    result['lat'],
                    result['lng'],
                    result['address'],
                  );
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D3436).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.map_rounded, size: 16, color: Color(0xFF2D3436)),
                    SizedBox(width: 6),
                    Text(
                      'الخريطة',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3436),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Obx(() => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller.locationController,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14,
              color: Color(0xFF2D3436),
            ),
            decoration: InputDecoration(
              hintText: 'أدخل الموقع أو اختره من الخريطة',
              hintStyle: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                color: Colors.grey[400],
              ),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(right: 12, left: 16),
                child: Icon(Icons.location_on_rounded, color: Colors.grey[400], size: 22),
              ),
              suffixIcon: controller.locationText.value.isNotEmpty
                  ? IconButton(
                icon: Icon(Icons.clear_rounded, color: Colors.grey[400], size: 20),
                onPressed: controller.clearLocation,
              )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
        )),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════
// IMAGES SECTION
// ══════════════════════════════════════════════════════════════

class _ImagesSection extends StatelessWidget {
  final CreateComplaintController controller;

  const _ImagesSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const _SectionTitle(title: 'الصور المرفقة'),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'اختياري',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
            Obx(() => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: controller.selectedImages.length >= 5
                    ? const Color(0xFFE74C3C).withOpacity(0.1)
                    : const Color(0xFF2D3436).withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${controller.selectedImages.length}/5',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: controller.selectedImages.length >= 5
                      ? const Color(0xFFE74C3C)
                      : const Color(0xFF2D3436),
                ),
              ),
            )),
          ],
        ),
        const SizedBox(height: 14),
        Obx(() => SizedBox(
          height: 110,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            children: [
              // Add Button
              if (controller.selectedImages.length < 5)
                _AddImageButton(controller: controller),

              // Images
              ...controller.selectedImages.asMap().entries.map((entry) {
                return _ImagePreview(
                  image: entry.value,
                  onRemove: () => controller.removeImage(entry.key),
                );
              }),
            ],
          ),
        )),
      ],
    );
  }
}

class _AddImageButton extends StatelessWidget {
  final CreateComplaintController controller;

  const _AddImageButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        HapticFeedback.lightImpact();
        final result = await ImageService.showImageSourcePicker(context: context);
        if (result != null) {
          controller.addImage(result);
        }
      },
      child: Container(
        width: 100,
        height: 100,
        margin: const EdgeInsets.only(left: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFF2D3436).withOpacity(0.15),
            width: 2,
            style: BorderStyle.solid,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_rounded,
              size: 32,
              color: const Color(0xFF2D3436).withOpacity(0.4),
            ),
            const SizedBox(height: 6),
            Text(
              'إضافة',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF2D3436).withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  final File image;
  final VoidCallback onRemove;

  const _ImagePreview({required this.image, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      margin: const EdgeInsets.only(left: 12),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.file(
                image,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                onRemove();
              },
              child: Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: Color(0xFFE74C3C),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// SUBMIT BUTTON
// ══════════════════════════════════════════════════════════════

class _SubmitButton extends StatelessWidget {
  final CreateComplaintController controller;

  const _SubmitButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() => GestureDetector(
      onTap: controller.isSubmitting.value
          ? null
          : () async {
        HapticFeedback.mediumImpact();
        final success = await controller.submitComplaint();
        if (success) {
          Get.back(result: true);
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: controller.isSubmitting.value
              ? const Color(0xFF2D3436).withOpacity(0.5)
              : const Color(0xFF2D3436),
          borderRadius: BorderRadius.circular(14),
          boxShadow: controller.isSubmitting.value
              ? null
              : [
            BoxShadow(
              color: const Color(0xFF2D3436).withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: controller.isSubmitting.value
              ? const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          )
              : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.send_rounded, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Text(
                'إرسال الشكوى',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}