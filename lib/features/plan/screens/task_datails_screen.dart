import 'package:flutter/material.dart';
// Importa el widget modal de video (ajusta la ruta según tu estructura de carpetas)
import '../widgets/video_player_model.dart'; 

class TaskDetailsScreen extends StatefulWidget {
  final String taskTitle;
  final String advisorName;
  final String date;
  final String description;
  final List<String> steps;
  final String pdfName;
  final String initialStatus; // 'Pending', 'In progress', o 'Completed'

  const TaskDetailsScreen({
    super.key,
    required this.taskTitle,
    required this.advisorName,
    required this.date,
    required this.description,
    required this.steps,
    required this.pdfName,
    required this.initialStatus,
  });

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late String _currentStatus;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.initialStatus;
  }

  // Función para obtener el color dinámico según el estado (Borde y textos)
  Color _getStatusColor(String status) {
    switch (status) {
      case 'In progress':
      case 'Pending':
        return const Color(0xFFF2A38D); // Tono naranja/salmón base
      case 'Completed':
        return Colors.green;
      default:
        return const Color(0xFFF2A38D);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final activeColor = _getStatusColor(_currentStatus);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: size.width * 0.06,
            vertical: 16.0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Barra superior (Botón Atrás y Título)
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () => Navigator.pop(context, _currentStatus),
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        "Details",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4A3C38),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 20),

              // 2. Selector de Estado (Pending / In progress / Completed con color dinámico)
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  decoration: BoxDecoration(
                    border: Border.all(color: activeColor, width: 1.5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _currentStatus,
                      icon: Icon(Icons.keyboard_arrow_down, color: activeColor),
                      items: const [
                        DropdownMenuItem(
                          value: 'Pending',
                          child: Text("Pending", style: TextStyle(color: Color(0xFFF2A38D), fontWeight: FontWeight.w600)),
                        ),
                        DropdownMenuItem(
                          value: 'In progress',
                          child: Text("In progress", style: TextStyle(color: Color(0xFFF2A38D), fontWeight: FontWeight.w600)),
                        ),
                        DropdownMenuItem(
                          value: 'Completed',
                          child: Text("Completed", style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _currentStatus = value;
                          });
                        }
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 3. Avatar de la Asesora
              const Center(
                child: CircleAvatar(
                  radius: 45,
                  backgroundImage: NetworkImage('https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150'),
                ),
              ),
              const SizedBox(height: 14),

              // 4. Título y Subtítulo
              Center(
                child: Text(
                  widget.taskTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4A3C38),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: Text(
                  "Assigned by ${widget.advisorName} - ${widget.date}",
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 24),

              // 5. Sección Descripción
              const Text(
                "Description",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF4A3C38)),
              ),
              const SizedBox(height: 8),
              Text(
                widget.description,
                style: const TextStyle(fontSize: 14, color: Colors.grey, height: 1.4),
              ),
              const SizedBox(height: 20),

              // 6. Pasos a Seguir
              if (widget.steps.isNotEmpty) ...[
                const Text(
                  "Steps to follow",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF4A3C38)),
                ),
                const SizedBox(height: 8),
                ...widget.steps.asMap().entries.map((entry) {
                  int index = entry.key;
                  String stepText = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6.0),
                    child: Text(
                      "${index + 1}. $stepText",
                      style: const TextStyle(fontSize: 14, color: Colors.grey, height: 1.4),
                    ),
                  );
                }),
                const SizedBox(height: 20),
              ],

              // 7. Recursos y Contenido
              const Text(
                "Resources & Content",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF4A3C38)),
              ),
              const SizedBox(height: 12),

              // Elemento PDF
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2)),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.picture_as_pdf, color: Colors.black, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.pdfName,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF4A3C38)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Lista horizontal de Videos conectada al nuevo Widget Modal
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildVideoCard(
                      context,
                      "Introduction & Weekly Guide Walkthrough",
                      'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=300',
                    ),
                    const SizedBox(width: 12),
                    _buildVideoCard(
                      context,
                      "Advanced Meal Prep Tips & Tracking",
                      'https://images.unsplash.com/photo-1498837167922-ddd27525d352?w=300',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // Tarjeta de video que invoca el modal independiente
  Widget _buildVideoCard(BuildContext context, String title, String imageUrl) {
    return GestureDetector(
      onTap: () {
        VideoPlayerModal.show(
          context,
          title: title,
          thumbnailUrl: imageUrl,
        );
      },
      child: Container(
        width: 260,
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(
            image: NetworkImage(imageUrl),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withOpacity(0.5),
            ),
            padding: const EdgeInsets.all(10),
            child: const Icon(Icons.play_arrow, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
  }
}