import 'package:flutter/material.dart';

import '../widgets/advisor_ui_components.dart';
import 'advisor_agenda_screen.dart';
import 'advisor_reviews_screen.dart';

class AdvisorAccountScreen extends StatefulWidget {
  const AdvisorAccountScreen({super.key});

  @override
  State<AdvisorAccountScreen> createState() => _AdvisorAccountScreenState();
}

class _AdvisorAccountScreenState extends State<AdvisorAccountScreen> {
  String _name = 'Daniel Espitia';
  String _email = 'daniel.espitia@email.com';
  String _language = 'Español';
  String _timeZone = 'Bogotá · GMT−5';
  bool _notificationsEnabled = true;

  Future<void> _editPersonalData() async {
    final nameController = TextEditingController(text: _name);
    final emailController = TextEditingController(text: _email);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AdvisorColors.canvas,
        title: const Text('Datos personales'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AdvisorColors.accent,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (saved == true && mounted) {
      setState(() {
        _name = nameController.text.trim().isEmpty
            ? _name
            : nameController.text.trim();
        _email = emailController.text.trim().isEmpty
            ? _email
            : emailController.text.trim();
      });
      _showMessage('Datos actualizados en esta vista.');
    }
    nameController.dispose();
    emailController.dispose();
  }

  Future<void> _chooseValue({
    required String title,
    required List<String> options,
    required String selected,
    required ValueChanged<String> onSelected,
  }) async {
    final value = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AdvisorColors.canvas,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AdvisorColors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              ...options.map(
                (option) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(option),
                  trailing: option == selected
                      ? const Icon(Icons.check, color: AdvisorColors.accent)
                      : null,
                  onTap: () => Navigator.pop(context, option),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (value != null && mounted) onSelected(value);
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AdvisorColors.canvas,
        title: const Text('¿Cerrar sesión?'),
        content: const Text('Tendrás que volver a iniciar sesión para entrar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AdvisorColors.accent,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (shouldLogout == true && mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  void _showPolicy(String title) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AdvisorColors.canvas,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AdvisorColors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'El contenido de este documento estará disponible cuando se definan las políticas de la plataforma.',
                style: TextStyle(
                  color: AdvisorColors.secondary,
                  height: 1.5,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdvisorColors.canvas,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const Center(
                    child: Text(
                      'Cuenta y preferencias',
                      style: TextStyle(
                        color: AdvisorColors.ink,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _AccountHeader(
                    name: _name,
                    email: _email,
                    onEdit: _editPersonalData,
                  ),
                  const SizedBox(height: 24),
                  const _SettingsHeading('Preferencias'),
                  const SizedBox(height: 10),
                  AdvisorSurfaceCard(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Column(
                      children: [
                        _SettingsRow(
                          icon: Icons.language_rounded,
                          title: 'Idioma',
                          value: _language,
                          onTap: () => _chooseValue(
                            title: 'Idioma',
                            options: const ['Español', 'English'],
                            selected: _language,
                            onSelected: (value) =>
                                setState(() => _language = value),
                          ),
                        ),
                        const _SettingsDivider(),
                        _SettingsRow(
                          icon: Icons.schedule_rounded,
                          title: 'Zona horaria',
                          value: _timeZone,
                          onTap: () => _chooseValue(
                            title: 'Zona horaria',
                            options: const [
                              'Bogotá · GMT−5',
                              'Ciudad de México · GMT−6',
                              'Buenos Aires · GMT−3',
                              'Madrid · GMT+1',
                            ],
                            selected: _timeZone,
                            onSelected: (value) =>
                                setState(() => _timeZone = value),
                          ),
                        ),
                        const _SettingsDivider(),
                        _SettingsRow(
                          icon: Icons.notifications_none_rounded,
                          title: 'Notificaciones',
                          subtitle: 'Sesiones, mensajes y tareas',
                          trailing: Switch.adaptive(
                            value: _notificationsEnabled,
                            activeTrackColor: AdvisorColors.accent,
                            onChanged: (value) =>
                                setState(() => _notificationsEnabled = value),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _SettingsHeading('Perfil profesional'),
                  const SizedBox(height: 10),
                  AdvisorSurfaceCard(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: _SettingsRow(
                      icon: Icons.work_outline_rounded,
                      title: 'Editar perfil profesional',
                      subtitle: 'Información visible para tus clientes',
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/advisor/profile/setup',
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _SettingsHeading('Actividad'),
                  const SizedBox(height: 10),
                  AdvisorSurfaceCard(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: _SettingsRow(
                      icon: Icons.star_outline_rounded,
                      title: 'Reseñas recibidas',
                      subtitle: 'Consulta calificaciones y comentarios',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AdvisorReviewsScreen(advisorName: _name),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _SettingsHeading('Legal y cuenta'),
                  const SizedBox(height: 10),
                  AdvisorSurfaceCard(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Column(
                      children: [
                        _SettingsRow(
                          icon: Icons.description_outlined,
                          title: 'Política de privacidad',
                          onTap: () => _showPolicy('Política de privacidad'),
                        ),
                        const _SettingsDivider(),
                        _SettingsRow(
                          icon: Icons.article_outlined,
                          title: 'Términos y condiciones',
                          onTap: () => _showPolicy('Términos y condiciones'),
                        ),
                        const _SettingsDivider(),
                        _SettingsRow(
                          icon: Icons.logout_rounded,
                          title: 'Cerrar sesión',
                          titleColor: AdvisorColors.accent,
                          iconColor: AdvisorColors.accent,
                          showChevron: false,
                          onTap: _confirmLogout,
                        ),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AdvisorBottomNavigation(
        currentIndex: 3,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, '/advisor/home');
              break;
            case 1:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const AdvisorAgendaScreen()),
              );
              break;
            case 2:
              Navigator.pushNamed(context, '/advisor/clients');
              break;
            case 3:
              break;
            case 4:
              Navigator.pushNamed(context, '/advisor/chats');
              break;
          }
        },
      ),
    );
  }
}

class _AccountHeader extends StatelessWidget {
  const _AccountHeader({
    required this.name,
    required this.email,
    required this.onEdit,
  });

  final String name;
  final String email;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AdvisorColors.accentSoft,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        AdvisorAvatar(name: name, radius: 34),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AdvisorColors.ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AdvisorColors.secondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 9),
              InkWell(
                onTap: onEdit,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      size: 15,
                      color: AdvisorColors.accent,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Editar datos personales',
                      style: TextStyle(
                        color: AdvisorColors.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SettingsHeading extends StatelessWidget {
  const _SettingsHeading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: const TextStyle(
      color: AdvisorColors.ink,
      fontSize: 17,
      fontWeight: FontWeight.w700,
    ),
  );
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.titleColor = AdvisorColors.ink,
    this.iconColor = AdvisorColors.secondary,
    this.showChevron = true,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final Color titleColor;
  final Color iconColor;
  final bool showChevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          Icon(icon, size: 22, color: iconColor),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      color: AdvisorColors.secondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (value != null) ...[
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                value!,
                textAlign: TextAlign.end,
                style: const TextStyle(
                  color: AdvisorColors.secondary,
                  fontSize: 12,
                ),
              ),
            ),
          ],
          ?trailing,
          if (showChevron && trailing == null)
            const Padding(
              padding: EdgeInsets.only(left: 7),
              child: Icon(
                Icons.chevron_right_rounded,
                color: AdvisorColors.secondary,
              ),
            ),
        ],
      ),
    ),
  );
}

class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider();

  @override
  Widget build(BuildContext context) => const Divider(
    height: 1,
    thickness: 1,
    color: AdvisorColors.border,
    indent: 34,
  );
}
