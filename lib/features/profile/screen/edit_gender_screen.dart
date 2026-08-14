import 'package:flutter/material.dart';

class EditGenderScreen extends StatefulWidget {
  final String initialGender;

  const EditGenderScreen({Key? key, required this.initialGender}) : super(key: key);

  @override
  State<EditGenderScreen> createState() => _EditGenderScreenState();
}

class _EditGenderScreenState extends State<EditGenderScreen> {
  late String _selectedGender;
  late String _originalGender;
  bool _hasChanged = false;

  final List<String> _genderOptions = [
    'Woman',
    'Men',
    'No binarie',
    'I prefer not say it',
  ];

  @override
  void initState() {
    super.initState();
    _originalGender = widget.initialGender;
    _selectedGender = widget.initialGender;
  }

  void _onGenderChanged(String? newGender) {
    if (newGender != null && newGender != _selectedGender) {
      setState(() {
        _selectedGender = newGender;
        _hasChanged = _selectedGender != _originalGender;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
              color: Colors.white,
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black, size: 18),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ),
        title: const Text(
          "Gender",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0, top: 8.0, bottom: 8.0),
            child: GestureDetector(
              onTap: _hasChanged
                  ? () {
                      Navigator.pop(context, _selectedGender);
                    }
                  : null,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _hasChanged ? const Color(0xFFC47B58) : Colors.grey.shade300,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        itemCount: _genderOptions.length,
        itemBuilder: (context, index) {
          final gender = _genderOptions[index];
          final isSelected = _selectedGender == gender;

          return InkWell(
            onTap: () => _onGenderChanged(gender),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    gender,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF1A1A1A),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Radio<String>(
                    value: gender,
                    groupValue: _selectedGender,
                    activeColor: const Color(0xFF1A1A1A),
                    onChanged: _onGenderChanged,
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