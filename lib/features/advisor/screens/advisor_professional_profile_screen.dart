import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../advisors/models/advisor_model.dart';
import '../../advisors/screens/advisor_profile_screen.dart';
import '../widgets/advisor_ui_components.dart';

class AdvisorProfessionalProfileScreen extends StatefulWidget {
  const AdvisorProfessionalProfileScreen({super.key});

  @override
  State<AdvisorProfessionalProfileScreen> createState() =>
      _AdvisorProfessionalProfileScreenState();
}

class _AdvisorProfessionalProfileScreenState
    extends State<AdvisorProfessionalProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'Daniel Espitia');
  final _professionController = TextEditingController(text: 'Coach');
  final _aboutController = TextEditingController(
    text:
        'Helping clients create meaningful routines and reach personal goals.',
  );
  final _yearsController = TextEditingController(text: '8');
  final _priceController = TextEditingController(text: '150.000');
  final _skills = <String>['Life Path Guidance', 'Fitness'];
  final _languages = <String>['Spanish', 'English'];
  final _experiences = <_ExperienceEntry>[
    _ExperienceEntry(
      role: 'Wellness Coach',
      workplace: 'Independent practice',
      years: '2018–2026',
      description: 'Guidance for clients working toward personal goals.',
    ),
    _ExperienceEntry(
      role: 'Personal Development Mentor',
      workplace: 'Open Path Studio',
      years: '2016–2018',
      description: 'One-to-one goal setting and accountability.',
    ),
  ];
  final _credentials = <_CredentialEntry>[
    _CredentialEntry(
      title: 'Wellness Coaching Certificate',
      issuer: 'Global Coaching Institute · 2022',
      fileName: 'certificate.pdf',
    ),
    _CredentialEntry(
      title: 'Personal Development Diploma',
      issuer: 'Learning Center · 2020',
      fileName: 'diploma.pdf',
    ),
  ];
  String _currency = 'COP';
  String _duration = '45 min';
  Uint8List? _avatarBytes;
  String? _credentialError;

  @override
  void dispose() {
    _nameController.dispose();
    _professionController.dispose();
    _aboutController.dispose();
    _yearsController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _addTag(List<String> values, String label) async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AdvisorColors.canvas,
        title: Text('Add $label'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(hintText: label),
          onSubmitted: (text) => Navigator.pop(dialogContext, text.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AdvisorColors.accent,
            ),
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || value.isEmpty || !mounted) return;
    setState(() {
      if (!values.any((item) => item.toLowerCase() == value.toLowerCase())) {
        values.add(value);
      }
    });
  }

  Future<void> _addExperience() async {
    final entry = await showDialog<_ExperienceEntry>(
      context: context,
      builder: (context) => const _ExperienceDialog(),
    );
    if (entry == null || !mounted) return;
    setState(() => _experiences.insert(0, entry));
  }

  Future<void> _editExperience(int index) async {
    final entry = await showDialog<_ExperienceEntry>(
      context: context,
      builder: (context) => _ExperienceDialog(entry: _experiences[index]),
    );
    if (entry == null || !mounted) return;
    setState(() => _experiences[index] = entry);
  }

  Future<void> _addCredential() async {
    final entry = await showDialog<_CredentialEntry>(
      context: context,
      builder: (context) => const _CredentialDialog(),
    );
    if (entry == null || !mounted) return;
    setState(() {
      _credentials.insert(0, entry);
      _credentialError = null;
    });
  }

  Future<void> _editCredential(int index) async {
    final entry = await showDialog<_CredentialEntry>(
      context: context,
      builder: (context) => _CredentialDialog(entry: _credentials[index]),
    );
    if (entry == null || !mounted) return;
    setState(() => _credentials[index] = entry);
  }

  Future<void> _attachCredentialFile(int index) async {
    setState(() => _credentialError = null);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
      );
      if (result == null || !mounted) return;
      setState(() => _credentials[index].fileName = result.files.single.name);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _credentialError = 'Could not attach the file. Try again.',
      );
    }
  }

  Future<void> _pickAvatar() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (result == null || !mounted) return;
      final bytes = result.files.single.bytes;
      if (bytes == null) {
        _showMessage('Could not preview that image. Try another file.');
        return;
      }
      setState(() => _avatarBytes = bytes);
    } catch (_) {
      if (!mounted) return;
      _showMessage('Could not select the profile photo. Try again.');
    }
  }

  double? _parsePrice() {
    var value = _priceController.text.trim().replaceAll(RegExp(r'[^0-9,.]'), '');
    if (_currency == 'COP') {
      value = value.replaceAll('.', '').replaceAll(',', '');
    } else if (value.contains(',') && value.contains('.')) {
      value = value.replaceAll(',', '');
    } else {
      value = value.replaceAll(',', '.');
    }
    return double.tryParse(value);
  }

  Advisor _buildPreviewAdvisor() {
    final experience = _experiences
        .map(
          (item) => AdvisorExperience(
            position: item.role,
            organization: item.workplace,
            period: item.years,
            description: item.description,
          ),
        )
        .toList();
    final credentials = _credentials.map((item) {
      final issuerParts = item.issuer.split('·');
      return AdvisorCredential(
        title: item.title,
        issuer: issuerParts.first.trim(),
        year: issuerParts.length > 1
            ? issuerParts.skip(1).join('·').trim()
            : '',
        fileName: item.fileName,
      );
    }).toList();

    return Advisor(
      name: _nameController.text.trim(),
      role: _professionController.text.trim(),
      rating: 0,
      reviewCount: 0,
      avatarUrl: '',
      avatarBytes: _avatarBytes,
      about: _aboutController.text.trim(),
      specialities: List.of(_skills),
      reviews: const [],
      price: _parsePrice() ?? 0,
      currency: _currency,
      priceDisplay: _priceController.text.trim(),
      durationMinutes: int.tryParse(_duration.replaceAll(' min', '')) ?? 45,
      yearsExperience: int.tryParse(_yearsController.text.trim()) ?? 0,
      experience: experience,
      credentials: credentials,
      languages: List.of(_languages),
    );
  }

  Future<void> _showPreview() async {
    if (!_formKey.currentState!.validate()) return;
    final price = _parsePrice();
    if (price == null || price <= 0) {
      _showMessage('Enter a valid price per session.');
      return;
    }
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => AdvisorProfileScreen(
          advisor: _buildPreviewAdvisor(),
        ),
      ),
    );
  }
  void _saveProfile() {
    if (!_formKey.currentState!.validate()) return;
    final price = _parsePrice();
    if (price == null || price <= 0) {
      _showMessage('Enter a valid price per session.');
      return;
    }
    _showMessage('Professional profile saved in this preview.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildAvatar(double radius) => CircleAvatar(
    radius: radius,
    backgroundColor: const Color(0xFFF1E8E3),
    backgroundImage: _avatarBytes == null ? null : MemoryImage(_avatarBytes!),
    child: _avatarBytes == null
        ? Text(
            _nameController.text.trim().isEmpty
                ? '?'
                : _nameController.text.trim().substring(0, 1).toUpperCase(),
            style: TextStyle(
              color: AdvisorColors.accent,
              fontSize: radius * 0.72,
              fontWeight: FontWeight.w600,
            ),
          )
        : null,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdvisorColors.canvas,
      appBar: AppBar(
        backgroundColor: AdvisorColors.canvas,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
          tooltip: 'Back',
        ),
        title: const Text('Professional profile'),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
          children: [
            Center(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  _buildAvatar(42),
                  Positioned(
                    right: -2,
                    bottom: 0,
                    child: Material(
                      color: AdvisorColors.accent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: _pickAvatar,
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 31,
                          height: 31,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt_outlined,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _ProfileField(
              label: 'Name',
              required: true,
              child: TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: _profileInputDecoration(),
                validator: _requiredField('Name'),
              ),
            ),
            _ProfileField(
              label: 'Profession',
              required: true,
              child: TextFormField(
                controller: _professionController,
                textCapitalization: TextCapitalization.words,
                decoration: _profileInputDecoration(),
                validator: _requiredField('Profession'),
              ),
            ),
            _ProfileField(
              label: 'Skills',
              required: true,
              child: _TagList(
                values: _skills,
                onAdd: () => _addTag(_skills, 'skill'),
                onRemove: (tag) => setState(() => _skills.remove(tag)),
              ),
            ),
            _ProfileField(
              label: 'About me',
              required: true,
              child: TextFormField(
                controller: _aboutController,
                minLines: 3,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: _profileInputDecoration(),
                validator: _requiredField('About me'),
              ),
            ),
            _ProfileField(
              label: 'Experience',
              required: true,
              child: TextFormField(
                controller: _yearsController,
                keyboardType: TextInputType.number,
                decoration: _profileInputDecoration(suffixText: 'years'),
                validator: _requiredField('Experience'),
              ),
            ),
            _ProfileField(
              label: 'Languages',
              required: true,
              child: _TagList(
                values: _languages,
                onAdd: () => _addTag(_languages, 'language'),
                onRemove: (tag) => setState(() => _languages.remove(tag)),
              ),
            ),
            const SizedBox(height: 4),
            _ExpandableProfileSection(
              icon: Icons.work_outline_rounded,
              title: 'Experience details',
              summary: '${_experiences.length} roles added',
              initiallyExpanded: false,
              child: Column(
                children: [
                  ..._experiences.asMap().entries.map((entry) {
                    final index = entry.key;
                    final experience = entry.value;
                    return _ExperienceCard(
                      experience: experience,
                      onEdit: () => _editExperience(index),
                      onRemove: () =>
                          setState(() => _experiences.removeAt(index)),
                    );
                  }),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _addExperience,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add experience'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _ExpandableProfileSection(
              icon: Icons.workspace_premium_outlined,
              title: 'Diplomas & certificates',
              summary: '${_credentials.length} documents',
              initiallyExpanded: false,
              child: Column(
                children: [
                  ..._credentials.asMap().entries.map((entry) {
                    final index = entry.key;
                    final credential = entry.value;
                    return _CredentialCard(
                      credential: credential,
                      onEdit: () => _editCredential(index),
                      onAttach: () => _attachCredentialFile(index),
                      onRemove: () =>
                          setState(() => _credentials.removeAt(index)),
                    );
                  }),
                  if (_credentialError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        _credentialError!,
                        style: const TextStyle(
                          color: AdvisorColors.accent,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _addCredential,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add diploma or certificate'),
                    ),
                  ),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Credentials help clients understand your professional background.',
                      style: TextStyle(
                        color: AdvisorColors.secondary,
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _ExpandableProfileSection(
              icon: Icons.videocam_outlined,
              title: 'Session setup',
              summary: 'Video call · $_duration',
              initiallyExpanded: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AdvisorColors.accentSoft,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: AdvisorColors.accent),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.videocam_outlined,
                          color: AdvisorColors.accent,
                        ),
                        SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Video call',
                                style: TextStyle(
                                  color: AdvisorColors.ink,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                'Sessions are held remotely',
                                style: TextStyle(
                                  color: AdvisorColors.secondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.check_circle, color: AdvisorColors.accent),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  const _SmallFieldLabel('Session duration'),
                  const SizedBox(height: 7),
                  Wrap(
                    spacing: 8,
                    children: ['30 min', '45 min', '60 min']
                        .map(
                          (duration) => ChoiceChip(
                            label: Text(duration),
                            selected: duration == _duration,
                            onSelected: (_) =>
                                setState(() => _duration = duration),
                            selectedColor: AdvisorColors.accent,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: duration == _duration
                                  ? AdvisorColors.accent
                                  : AdvisorColors.border,
                            ),
                            labelStyle: TextStyle(
                              color: duration == _duration
                                  ? Colors.white
                                  : AdvisorColors.ink,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            showCheckmark: false,
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 15),
                  const _SmallFieldLabel('Price per session', required: true),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      SizedBox(
                        width: 94,
                        child: DropdownButtonFormField<String>(
                          initialValue: _currency,
                          decoration: _profileInputDecoration(),
                          items: const ['COP', 'USD', 'EUR']
                              .map(
                                (currency) => DropdownMenuItem(
                                  value: currency,
                                  child: Text(currency),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _currency = value);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _priceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: _profileInputDecoration(
                            hintText: '150.000',
                          ),
                          validator: _requiredField('Price'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Clients will see the price before booking.',
                    style: TextStyle(
                      color: AdvisorColors.secondary,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _showPreview,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AdvisorColors.border),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.visibility_outlined, size: 18),
                          SizedBox(width: 8),
                          Expanded(child: Text('Preview client profile')),
                          Icon(Icons.chevron_right_rounded, size: 19),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          decoration: BoxDecoration(
            color: AdvisorColors.canvas,
            border: Border(top: BorderSide(color: AdvisorColors.border)),
          ),
          child: AdvisorPrimaryButton(
            label: 'Save profile',
            onPressed: _saveProfile,
          ),
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.label,
    required this.child,
    this.required = false,
  });

  final String label;
  final Widget child;
  final bool required;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SmallFieldLabel(label, required: required),
        const SizedBox(height: 6),
        child,
      ],
    ),
  );
}

class _SmallFieldLabel extends StatelessWidget {
  const _SmallFieldLabel(this.label, {this.required = false});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      text: label,
      style: const TextStyle(
        color: AdvisorColors.ink,
        fontWeight: FontWeight.w700,
        fontSize: 13,
      ),
      children: [
        if (required)
          const TextSpan(
            text: ' *',
            style: TextStyle(color: AdvisorColors.accent),
          ),
      ],
    ),
  );
}

class _TagList extends StatelessWidget {
  const _TagList({
    required this.values,
    required this.onAdd,
    required this.onRemove,
  });

  final List<String> values;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      ...values.map(
        (value) => InputChip(
          label: Text(value),
          onDeleted: () => onRemove(value),
          deleteIconColor: AdvisorColors.accent,
          backgroundColor: AdvisorColors.accentSoft,
          side: BorderSide.none,
          labelStyle: const TextStyle(
            color: AdvisorColors.ink,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
          visualDensity: VisualDensity.compact,
        ),
      ),
      ActionChip(
        label: const Text('+ Add'),
        onPressed: onAdd,
        backgroundColor: Colors.white,
        side: const BorderSide(color: AdvisorColors.accent),
        labelStyle: const TextStyle(color: AdvisorColors.accent, fontSize: 11),
        visualDensity: VisualDensity.compact,
      ),
    ],
  );
}

class _ExpandableProfileSection extends StatefulWidget {
  const _ExpandableProfileSection({
    required this.icon,
    required this.title,
    required this.summary,
    required this.child,
    required this.initiallyExpanded,
  });

  final IconData icon;
  final String title;
  final String summary;
  final Widget child;
  final bool initiallyExpanded;

  @override
  State<_ExpandableProfileSection> createState() =>
      _ExpandableProfileSectionState();
}

class _ExpandableProfileSectionState extends State<_ExpandableProfileSection> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 180),
    decoration: BoxDecoration(
      color: _expanded
          ? AdvisorColors.accentSoft.withValues(alpha: 0.5)
          : Colors.white,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(
        color: _expanded ? AdvisorColors.accent : AdvisorColors.border,
      ),
    ),
    child: Column(
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            child: Row(
              children: [
                Icon(widget.icon, color: AdvisorColors.accent, size: 21),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          color: AdvisorColors.ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.summary,
                        style: const TextStyle(
                          color: AdvisorColors.secondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  color: AdvisorColors.ink,
                ),
              ],
            ),
          ),
        ),
        if (_expanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: widget.child,
          ),
      ],
    ),
  );
}

class _ExperienceEntry {
  const _ExperienceEntry({
    required this.role,
    required this.workplace,
    required this.years,
    required this.description,
  });

  final String role;
  final String workplace;
  final String years;
  final String description;
}

class _ExperienceCard extends StatelessWidget {
  const _ExperienceCard({
    required this.experience,
    required this.onEdit,
    required this.onRemove,
  });

  final _ExperienceEntry experience;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.fromLTRB(11, 10, 4, 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AdvisorColors.border),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                experience.role,
                style: const TextStyle(
                  color: AdvisorColors.ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${experience.workplace} · ${experience.years}',
                style: const TextStyle(
                  color: AdvisorColors.secondary,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                experience.description,
                style: const TextStyle(color: AdvisorColors.ink, fontSize: 10),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined, size: 17),
          tooltip: 'Edit experience',
        ),
        IconButton(
          onPressed: onRemove,
          icon: const Icon(Icons.close, size: 17),
          tooltip: 'Remove experience',
        ),
      ],
    ),
  );
}

class _CredentialEntry {
  _CredentialEntry({required this.title, required this.issuer, this.fileName});

  final String title;
  final String issuer;
  String? fileName;
}

class _CredentialCard extends StatelessWidget {
  const _CredentialCard({
    required this.credential,
    required this.onEdit,
    required this.onAttach,
    required this.onRemove,
  });

  final _CredentialEntry credential;
  final VoidCallback onEdit;
  final VoidCallback onAttach;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.fromLTRB(11, 10, 4, 9),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AdvisorColors.border),
    ),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    credential.title,
                    style: const TextStyle(
                      color: AdvisorColors.ink,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    credential.issuer,
                    style: const TextStyle(
                      color: AdvisorColors.secondary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined, size: 17),
              tooltip: 'Edit credential',
            ),
            IconButton(
              onPressed: onRemove,
              icon: const Icon(Icons.close, size: 17),
              tooltip: 'Remove credential',
            ),
          ],
        ),
        const SizedBox(height: 5),
        InkWell(
          onTap: onAttach,
          borderRadius: BorderRadius.circular(9),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: BoxDecoration(
              color: AdvisorColors.accentSoft,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.description_outlined,
                  color: AdvisorColors.accent,
                  size: 17,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    credential.fileName ?? 'Attach certificate file',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AdvisorColors.ink,
                      fontSize: 10,
                    ),
                  ),
                ),
                const Icon(
                  Icons.attach_file,
                  size: 15,
                  color: AdvisorColors.accent,
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _ExperienceDialog extends StatefulWidget {
  const _ExperienceDialog({this.entry});

  final _ExperienceEntry? entry;

  @override
  State<_ExperienceDialog> createState() => _ExperienceDialogState();
}

class _ExperienceDialogState extends State<_ExperienceDialog> {
  late final _role = TextEditingController(text: widget.entry?.role ?? '');
  late final _workplace = TextEditingController(
    text: widget.entry?.workplace ?? '',
  );
  late final _years = TextEditingController(text: widget.entry?.years ?? '');
  late final _description = TextEditingController(
    text: widget.entry?.description ?? '',
  );

  @override
  void dispose() {
    _role.dispose();
    _workplace.dispose();
    _years.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AdvisorColors.canvas,
    title: Text(widget.entry == null ? 'Add experience' : 'Edit experience'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _role,
            decoration: const InputDecoration(labelText: 'Role'),
          ),
          TextField(
            controller: _workplace,
            decoration: const InputDecoration(labelText: 'Organization'),
          ),
          TextField(
            controller: _years,
            decoration: const InputDecoration(labelText: 'Years'),
          ),
          TextField(
            controller: _description,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: AdvisorColors.accent),
        onPressed: () {
          if (_role.text.trim().isEmpty || _workplace.text.trim().isEmpty) {
            return;
          }
          Navigator.pop(
            context,
            _ExperienceEntry(
              role: _role.text.trim(),
              workplace: _workplace.text.trim(),
              years: _years.text.trim(),
              description: _description.text.trim(),
            ),
          );
        },
        child: const Text('Save'),
      ),
    ],
  );
}

class _CredentialDialog extends StatefulWidget {
  const _CredentialDialog({this.entry});

  final _CredentialEntry? entry;

  @override
  State<_CredentialDialog> createState() => _CredentialDialogState();
}

class _CredentialDialogState extends State<_CredentialDialog> {
  late final _title = TextEditingController(text: widget.entry?.title ?? '');
  late final _issuer = TextEditingController(text: widget.entry?.issuer ?? '');

  @override
  void dispose() {
    _title.dispose();
    _issuer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AdvisorColors.canvas,
    title: Text(widget.entry == null ? 'Add credential' : 'Edit credential'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _title,
          decoration: const InputDecoration(
            labelText: 'Diploma or certificate',
          ),
        ),
        TextField(
          controller: _issuer,
          decoration: const InputDecoration(labelText: 'Institution · year'),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: AdvisorColors.accent),
        onPressed: () {
          if (_title.text.trim().isEmpty) return;
          Navigator.pop(
            context,
            _CredentialEntry(
              title: _title.text.trim(),
              issuer: _issuer.text.trim(),
              fileName: widget.entry?.fileName,
            ),
          );
        },
        child: const Text('Save'),
      ),
    ],
  );
}

String? Function(String?) _requiredField(String name) => (value) {
  if (value == null || value.trim().isEmpty) return '$name is required.';
  return null;
};

InputDecoration _profileInputDecoration({
  String? hintText,
  String? suffixText,
}) => InputDecoration(
  hintText: hintText,
  suffixText: suffixText,
  isDense: true,
  filled: true,
  fillColor: Colors.white,
  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(11),
    borderSide: const BorderSide(color: AdvisorColors.border),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(11),
    borderSide: const BorderSide(color: AdvisorColors.border),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(11),
    borderSide: const BorderSide(color: AdvisorColors.accent, width: 1.3),
  ),
);
