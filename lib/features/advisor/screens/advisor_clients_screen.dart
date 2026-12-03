import 'package:flutter/material.dart';

import '../../chat/screen/chat_room_screen.dart';
import '../models/advisor_client.dart';
import '../widgets/advisor_ui_components.dart';
import 'advisor_agenda_screen.dart';
import 'advisor_client_details_screen.dart';

enum _ClientFilter { all, active, unread }

class AdvisorClientsScreen extends StatefulWidget {
  const AdvisorClientsScreen({super.key});

  @override
  State<AdvisorClientsScreen> createState() => _AdvisorClientsScreenState();
}

class _AdvisorClientsScreenState extends State<AdvisorClientsScreen> {
  final _searchController = TextEditingController();
  _ClientFilter _filter = _ClientFilter.all;

  List<AdvisorClient> get _visibleClients {
    final query = _searchController.text.trim().toLowerCase();
    return AdvisorClient.all.where((client) {
      final matchesFilter = switch (_filter) {
        _ClientFilter.all => true,
        _ClientFilter.active => client.isActive,
        _ClientFilter.unread => client.unreadCount > 0,
      };
      final matchesQuery =
          query.isEmpty ||
          client.name.toLowerCase().contains(query) ||
          client.profession.toLowerCase().contains(query);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openClient(AdvisorClient client) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdvisorClientDetailsScreen(client: client),
      ),
    );
  }

  void _openChat(AdvisorClient client) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatRoomScreen(
          clientName: client.name,
          clientSpecialty: client.profession,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final clients = _visibleClients;
    final unreadCount = AdvisorClient.all.fold<int>(
      0,
      (total, client) => total + client.unreadCount,
    );

    return Scaffold(
      backgroundColor: AdvisorColors.canvas,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Clientes',
                          style: TextStyle(
                            color: AdvisorColors.ink,
                            fontSize: 27,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (unreadCount > 0)
                        _UnreadMessagesBadge(
                          count: unreadCount,
                          onTap: () => setState(() {
                            _filter = _filter == _ClientFilter.unread
                                ? _ClientFilter.all
                                : _ClientFilter.unread;
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Personas con las que has tenido asesorías',
                    style: TextStyle(
                      color: AdvisorColors.secondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 17),
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Buscar cliente',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AdvisorColors.border,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AdvisorColors.border,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AdvisorColors.accent,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ClientFilters(
                    selected: _filter,
                    onSelected: (filter) => setState(() => _filter = filter),
                  ),
                  const SizedBox(height: 17),
                  Text(
                    '${clients.length} ${clients.length == 1 ? 'cliente' : 'clientes'}',
                    style: const TextStyle(
                      color: AdvisorColors.secondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 9),
                  if (clients.isEmpty)
                    const _EmptyClientsCard()
                  else
                    ...clients.map(
                      (client) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ClientCard(
                          client: client,
                          onTap: () => _openClient(client),
                          onChat: () => _openChat(client),
                        ),
                      ),
                    ),
                ]),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AdvisorBottomNavigation(
        currentIndex: 2,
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
              break;
            case 3:
              Navigator.pushNamed(context, '/advisor/account');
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

class _ClientCard extends StatelessWidget {
  const _ClientCard({
    required this.client,
    required this.onTap,
    required this.onChat,
  });

  final AdvisorClient client;
  final VoidCallback onTap;
  final VoidCallback onChat;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: AdvisorSurfaceCard(
        padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
        child: Row(
          children: [
            AdvisorAvatar(name: client.name, radius: 27),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    client.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AdvisorColors.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    client.profession,
                    style: const TextStyle(
                      color: AdvisorColors.ink,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    client.lastActivity,
                    style: const TextStyle(
                      color: AdvisorColors.secondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AdvisorColors.secondary,
              size: 21,
            ),
            const SizedBox(width: 2),
            SizedBox(
              width: 42,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  IconButton(
                    onPressed: onChat,
                    tooltip: 'Abrir chat con ${client.name}',
                    icon: const Icon(
                      Icons.chat_bubble_outline_rounded,
                      color: AdvisorColors.accent,
                      size: 21,
                    ),
                  ),
                  if (client.unreadCount > 0)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 17,
                        height: 17,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AdvisorColors.accent,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${client.unreadCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ClientFilters extends StatelessWidget {
  const _ClientFilters({required this.selected, required this.onSelected});

  final _ClientFilter selected;
  final ValueChanged<_ClientFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    const filters = [
      (_ClientFilter.all, 'Todos'),
      (_ClientFilter.active, 'Activos'),
      (_ClientFilter.unread, 'No leídos'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final isSelected = filter.$1 == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 7),
            child: ChoiceChip(
              label: Text(filter.$2),
              selected: isSelected,
              onSelected: (_) => onSelected(filter.$1),
              selectedColor: AdvisorColors.accent,
              backgroundColor: Colors.white,
              side: BorderSide(
                color: isSelected ? AdvisorColors.accent : AdvisorColors.border,
              ),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AdvisorColors.ink,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _UnreadMessagesBadge extends StatelessWidget {
  const _UnreadMessagesBadge({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    tooltip: 'Filtrar conversaciones no leídas',
    icon: Stack(
      clipBehavior: Clip.none,
      children: [
        const Icon(Icons.chat_bubble_outline_rounded, color: AdvisorColors.ink),
        Positioned(
          right: -7,
          top: -6,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: AdvisorColors.accent,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _EmptyClientsCard extends StatelessWidget {
  const _EmptyClientsCard();

  @override
  Widget build(BuildContext context) => const AdvisorSurfaceCard(
    child: Column(
      children: [
        Icon(
          Icons.people_outline_rounded,
          color: AdvisorColors.accent,
          size: 32,
        ),
        SizedBox(height: 8),
        Text(
          'No hay clientes que coincidan.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AdvisorColors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Prueba otra búsqueda o cambia el filtro.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AdvisorColors.secondary, fontSize: 12),
        ),
      ],
    ),
  );
}
