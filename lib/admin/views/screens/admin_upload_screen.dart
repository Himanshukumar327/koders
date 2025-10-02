import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../controllers/admin_upload_event_controller.dart';

class AdminEventUploadScreen extends StatelessWidget {
  AdminEventUploadScreen({super.key});

  final controller = Get.put(AdminEventController());
  final _formKey = GlobalKey<FormState>();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController capacityController = TextEditingController();
  final TextEditingController imageUrlController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text("Upload Event", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Header
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text("Event Details", style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal)),
              ),
              const SizedBox(height: 12),

              // Title
              _buildTextField(titleController, "Event Title", Icons.event_note, false),
              const SizedBox(height: 12),

              // Date
              GestureDetector(
                onTap: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) dateController.text = DateFormat('yyyy-MM-dd').format(picked);
                },
                child: AbsorbPointer(
                  child: _buildTextField(dateController, "Event Date", Icons.calendar_today, false),
                ),
              ),
              const SizedBox(height: 12),

              // Location
              _buildTextField(locationController, "Location", Icons.location_on, false),
              const SizedBox(height: 12),

              // Description
              _buildTextField(descriptionController, "Description", Icons.description, true, maxLines: 3),
              const SizedBox(height: 12),

              // Capacity
              _buildTextField(capacityController, "Capacity", Icons.people, false, keyboardType: TextInputType.number),
              const SizedBox(height: 12),

              // Image URL
              _buildTextField(imageUrlController, "Image URL / Path", Icons.image, false),
              const SizedBox(height: 20),

              // Upload Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.teal,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final eventData = {
                        "title": titleController.text.trim(),
                        "date": dateController.text.trim(),
                        "location": locationController.text.trim(),
                        "description": descriptionController.text.trim(),
                        "capacity": int.parse(capacityController.text.trim()),
                        "imageUrl": imageUrlController.text.trim(),
                      };
                      await controller.uploadEvent(eventData);

                      Get.snackbar(
                        "Success",
                        "Event uploaded successfully",
                        backgroundColor: Colors.green,
                        colorText: Colors.white,
                      );

                      // Clear fields
                      titleController.clear();
                      dateController.clear();
                      locationController.clear();
                      descriptionController.clear();
                      capacityController.clear();
                      imageUrlController.clear();
                    }
                  },
                  child: Text("Upload Event", style: GoogleFonts.poppins(color: Colors.white,fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Reusable TextField Widget
  Widget _buildTextField(TextEditingController controller, String label, IconData icon, bool isMultiline, {int maxLines = 1, TextInputType? keyboardType}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: TextFormField(
        controller: controller,
        maxLines: isMultiline ? maxLines : 1,
        keyboardType: keyboardType ?? TextInputType.text,
        validator: (val) => val == null || val.isEmpty ? "Enter $label" : null,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.teal),
          labelText: label,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        ),
      ),
    );
  }
}
