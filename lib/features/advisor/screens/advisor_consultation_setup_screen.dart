import 'package:flutter/material.dart';

import '../widgets/advisor_ui_components.dart';

class AdvisorConsultationSetupScreen extends StatefulWidget {
  const AdvisorConsultationSetupScreen({super.key});

  @override
  State<AdvisorConsultationSetupScreen> createState() =>
      _AdvisorConsultationSetupScreenState();
}

class _AdvisorConsultationSetupScreenState
    extends State<AdvisorConsultationSetupScreen> {
  final _priceController = TextEditingController(text: '120');
  String _duration = '45 min';
  String _currency = 'USD';
  String _timeZone = 'Bogotá (GMT-5)';
  String _cancellationPolicy = 'Hasta 24 horas antes';

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  void _save() {
    final price = double.tryParse(_priceController.text.trim());
    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa un precio válido.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Configuración guardada en esta vista.')),
    );
  }

  void _showPreview() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AdvisorColors.canvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AdvisorColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Así lo verá el cliente',
              style: TextStyle(
                color: AdvisorColors.ink,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            AdvisorSurfaceCard(
              child: Row(
                children: [
                  const Icon(
                    Icons.videocam_outlined,
                    color: AdvisorColors.accent,
                    size: 26,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Videollamada · $_duration · $_currency ${_priceController.text}',
                      style: const TextStyle(
                        color: AdvisorColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Zona horaria: $_timeZone\nCancelación: $_cancellationPolicy',
              style: const TextStyle(
                color: AdvisorColors.secondary,
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdvisorColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            _SetupAppBar(onSave: _save),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                children: [
                  const _SetupProgress(),
                  const SizedBox(height: 18),
                  const Text(
                    'Define cómo será la sesión que podrán reservar tus clientes.',
                    style: TextStyle(
                      color: AdvisorColors.secondary,
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const AdvisorFormSection(
                    title: 'Modalidad de atención',
                    helper:
                        'Para este MVP, las asesorías se realizan por videollamada.',
                    child: _VideoCallOnlyOption(),
                  ),
                  const SizedBox(height: 14),
                  AdvisorFormSection(
                    title: 'Duración de la sesión',
                    child: Wrap(
                      spacing: 7,
                      runSpacing: 2,
                      children: ['30 min', '45 min', '60 min']
                          .map(
                            (duration) => AdvisorChoiceChip(
                              label: duration,
                              selected: _duration == duration,
                              onTap: () => setState(() => _duration = duration),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AdvisorFormSection(
                    title: 'Precio por sesión',
                    helper: 'El cliente verá este valor antes de reservar.',
                    child: Row(
                      children: [
                        SizedBox(
                          width: 108,
                          child: _FormDropdown<String>(
                            value: _currency,
                            items: const ['USD', 'COP', 'EUR'],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _currency = value);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _priceController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: _inputDecoration(
                              hint: 'Ej. 120',
                              prefix: null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AdvisorFormSection(
                    title: 'Zona horaria',
                    child: _FormDropdown<String>(
                      value: _timeZone,
                      items: const [
                        'Bogotá (GMT-5)',
                        'Ciudad de México (GMT-6)',
                        'Buenos Aires (GMT-3)',
                        'Madrid (GMT+1)',
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _timeZone = value);
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  AdvisorFormSection(
                    title: 'Política de cancelación',
                    child: _FormDropdown<String>(
                      value: _cancellationPolicy,
                      items: const [
                        'Hasta 24 horas antes',
                        'Hasta 12 horas antes',
                        'No se permiten cancelaciones',
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _cancellationPolicy = value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: _showPreview,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AdvisorColors.accentSoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.visibility_outlined,
                            size: 22,
                            color: AdvisorColors.ink,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Así verán tus condiciones al reservar',
                              style: TextStyle(
                                color: AdvisorColors.ink,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Text(
                            'Vista previa',
                            style: TextStyle(
                              color: AdvisorColors.accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: AdvisorPrimaryButton(
                label: 'Guardar y continuar',
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetupAppBar extends StatelessWidget {
  const _SetupAppBar({required this.onSave});

  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          IconButton(
            tooltip: 'Volver',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, color: AdvisorColors.ink),
          ),
          const Expanded(
            child: Text(
              'Configura tu asesoría',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AdvisorColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            onPressed: onSave,
            child: const Text(
              'Guardar',
              style: TextStyle(
                color: AdvisorColors.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SetupProgress extends StatelessWidget {
  const _SetupProgress();

  @override
  Widget build(BuildContext context) {
    return AdvisorSurfaceCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Perfil público',
                  style: TextStyle(
                    color: AdvisorColors.ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              Text(
                'Paso 2 de 2',
                style: TextStyle(color: AdvisorColors.secondary, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 11),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: const LinearProgressIndicator(
              value: 1,
              minHeight: 6,
              backgroundColor: Color(0xFFF1D5C8),
              valueColor: AlwaysStoppedAnimation(AdvisorColors.accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoCallOnlyOption extends StatelessWidget {
  const _VideoCallOnlyOption();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AdvisorColors.accentSoft,
        border: Border.all(color: AdvisorColors.accent),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        children: [
          Icon(Icons.videocam_outlined, color: AdvisorColors.accent, size: 25),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Videollamada',
              style: TextStyle(
                color: AdvisorColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Icon(Icons.check_circle, color: AdvisorColors.accent, size: 21),
        ],
      ),
    );
  }
}

class _FormDropdown<T> extends StatelessWidget {
  const _FormDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final List<T> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      icon: const Icon(
        Icons.keyboard_arrow_down,
        color: AdvisorColors.secondary,
      ),
      decoration: _inputDecoration(),
      items: items
          .map((item) => DropdownMenuItem<T>(value: item, child: Text('$item')))
          .toList(),
      onChanged: onChanged,
      style: const TextStyle(color: AdvisorColors.ink, fontSize: 13),
    );
  }
}

InputDecoration _inputDecoration({String? hint, String? prefix}) {
  return InputDecoration(
    hintText: hint,
    prefixText: prefix,
    isDense: true,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: AdvisorColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: AdvisorColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: AdvisorColors.accent, width: 1.4),
    ),
  );
}
