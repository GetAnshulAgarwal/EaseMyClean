import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/form_provider.dart';

class DynamicFormScreen extends StatefulWidget {
  final int ticketId;
  const DynamicFormScreen({super.key, required this.ticketId});

  @override
  State<DynamicFormScreen> createState() => _DynamicFormScreenState();
}

class _DynamicFormScreenState extends State<DynamicFormScreen> {
  final remarkCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  late Future<Map<String, dynamic>> _formFuture;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // (Existing initState logic kept exactly as provided)
    _formFuture = context.read<FormProvider>().fetchForm(widget.ticketId).then((data) {
      final provider = context.read<FormProvider>();
      final fields = data['fields'] as List;
      int restoreIndex = 0;
      for (int i = 0; i < fields.length; i++) {
        final key = fields[i]['key'];
        if (provider.formData.containsKey(key) || provider.files.containsKey(key)) {
          restoreIndex = i + 1;
        } else {
          break;
        }
      }
      if (restoreIndex >= fields.length) restoreIndex = fields.length;
      setState(() => _currentIndex = restoreIndex);
      return data;
    });
  }

  // (Existing logic functions kept exactly as provided)
  Future<void> _pickFileOrCamera(String key) async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.camera_alt)),
              title: const Text('Take Photo'),
              onTap: () async {
                Navigator.pop(context);
                final image = await _picker.pickImage(source: ImageSource.camera, imageQuality: 80);
                if (!mounted || image == null) return;
                context.read<FormProvider>().addFile(key, image.path);
              },
            ),
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.folder)),
              title: const Text('Choose from Files'),
              onTap: () async {
                Navigator.pop(context);
                final result = await FilePicker.platform.pickFiles();
                if (!mounted || result == null) return;
                context.read<FormProvider>().addFile(key, result.files.first.path!);
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  bool _canProceed(Map<String, dynamic> formMap, FormProvider provider) {
    final fields = formMap['fields'] as List;
    final bool hasRemark = formMap['hasRemark'] ?? false;
    if (hasRemark && _currentIndex == fields.length) return true;
    final field = fields[_currentIndex];
    final key = field['key'];
    final bool isRequired = field['required'] ?? false;
    if (!isRequired) return true;
    if (field['type'] == 'file') {
      return provider.files.containsKey(key);
    } else {
      final val = provider.formData[key];
      return val != null && val.toString().trim().isNotEmpty;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FormProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Verification Form', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _formFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));

          final formMap = snapshot.data!;
          final fields = formMap['fields'] as List;
          final bool hasRemark = formMap['hasRemark'] ?? false;
          final int totalSteps = fields.length + (hasRemark ? 1 : 0);
          final bool isLastPage = _currentIndex == totalSteps - 1;
          final bool nextEnabled = _canProceed(formMap, provider);

          return Column(
            children: [
              // Progress Bar
              LinearProgressIndicator(
                value: (totalSteps == 0) ? 0 : (_currentIndex + 1) / totalSteps,
                backgroundColor: Colors.blue.withOpacity(0.1),
                minHeight: 6,
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 32),
                        _buildCurrentField(fields, hasRemark, provider),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom Navigation
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
                ),
                child: Row(
                  children: [
                    if (_currentIndex > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _currentIndex--),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: const BorderSide(color: Colors.blue),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text("Previous"),
                        ),
                      )
                    else
                      const Spacer(),

                    const SizedBox(width: 16),

                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: nextEnabled ? () async {
                          if (isLastPage) {
                            try {
                              await provider.submitForm(ticketId: widget.ticketId, remark: remarkCtrl.text);
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Form Submitted!')));
                              Navigator.pop(context);
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
                            }
                          } else {
                            setState(() => _currentIndex++);
                          }
                        } : null,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: Text(isLastPage ? "Finish & Submit" : "Continue"),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCurrentField(List fields, bool hasRemark, FormProvider provider) {
    if (hasRemark && _currentIndex == fields.length) {
      return _buildFieldContainer(
        title: "Final Remarks",
        subtitle: "Add any additional notes for this ticket (Optional)",
        child: TextField(
          controller: remarkCtrl,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: "Type your remarks here...",
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
      );
    }

    final field = fields[_currentIndex];
    return _buildFieldContainer(
      title: field['label'],
      subtitle: (field['required'] ?? false) ? "This field is required *" : "You can skip this if you like",
      stepText: "STEP ${_currentIndex + 1} OF ${hasRemark ? fields.length + 1 : fields.length}",
      child: field['type'] == 'file'
          ? _buildFileWidget(field['key'], provider)
          : _buildTextWidget(field['key'], field['label'], provider),
    );
  }

  Widget _buildFieldContainer({required String title, required String subtitle, String? stepText, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (stepText != null) Text(stepText, style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, letterSpacing: 1.2, fontSize: 12)),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
        const SizedBox(height: 32),
        child,
      ],
    );
  }

  Widget _buildFileWidget(String key, FormProvider provider) {
    final selectedFile = provider.files[key];
    return InkWell(
      onTap: () => _pickFileOrCamera(key),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: selectedFile != null ? Colors.blue.withOpacity(0.05) : Colors.grey[50],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selectedFile != null ? Colors.blue : Colors.grey.shade300, width: 2, style: BorderStyle.solid),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selectedFile != null ? Icons.check_circle_rounded : Icons.cloud_upload_outlined,
              size: 48,
              color: selectedFile != null ? Colors.green : Colors.blue,
            ),
            const SizedBox(height: 12),
            Text(
              selectedFile != null ? selectedFile.name : "Capture or Upload File",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (selectedFile == null) Text("Tap to select", style: TextStyle(color: Colors.grey[500], fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildTextWidget(String key, String label, FormProvider provider) {
    return TextFormField(
      key: ValueKey(key),
      initialValue: provider.formData[key],
      onChanged: (value) => provider.setText(key, value),
      decoration: InputDecoration(
        labelText: "Enter $label",
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }
}