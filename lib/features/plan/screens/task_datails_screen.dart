import 'package:flutter/material.dart';

class TaskDetailsScreen extends StatefulWidget {
  final String taskTitle;
  final String advisorName;
  final String date;
  final String description;
  final List<String> steps;
  final String pdfName;
  final bool isCompleted;

  const TaskDetailsScreen({
    super.key,
    required this.taskTitle,
    required this.advisorName,
    required this.date,
    required this.description,
    required this.steps,
    required this.pdfName,
    required this.isCompleted,
  });

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late bool _completed;

  @override
  void initState() {
    super.initState();
    _completed = widget.isCompleted;
  }

  @override
  Widget build(BuildContext context) {
    // Obtenemos las dimensiones para asegurar responsividad
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: size.width * 0.06, // Margen dinámico según pantalla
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
                      onPressed: () => Navigator.pop(context),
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
                  const SizedBox(width: 48), // Para equilibrar el espacio del botón
                ],
              ),
              const SizedBox(height: 24),

              // 2. Estado interactivo (Dropdown o Selector de Estado)
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFF2A38D)),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<bool>(
                      value: _completed,
                      icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFFF2A38D)),
                      items: const [
                        DropdownMenuItem(
                          value: false,
                          child: Text("Pending", style: TextStyle(color: Color(0xFFF2A38D), fontWeight: FontWeight.w600)),
                        ),
                        DropdownMenuItem(
                          value: true,
                          child: Text("Completed", style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _completed = value;
                          });
                        }
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 3. Avatar del Asesor
              const Center(
                child: CircleAvatar(
                  radius: 45,
                  backgroundImage: NetworkImage('https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150'),
                ),
              ),
              const SizedBox(height: 16),

              // 4. Título de la Tarea y Asesor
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
              const SizedBox(height: 6),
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
              const SizedBox(height: 24),

              // 6. Sección Pasos a Seguir (Steps to follow)
              if (widget.steps.isNotEmpty) ...[
                const Text(
                  "Steps to follow",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF4A3C38)),
                ),
                const SizedBox(height: 10),
                ...widget.steps.asMap().entries.map((entry) {
                  int index = entry.key;
                  String stepText = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      "${index + 1}. $stepText",
                      style: const TextStyle(fontSize: 14, color: Colors.grey, height: 1.4),
                    ),
                  );
                }),
                const SizedBox(height: 24),
              ],

              // 7. Recursos y Contenido (Archivos PDF y Multimedia Responsive)
              const Text(
                "Resources & Content",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF4A3C38)),
              ),
              const SizedBox(height: 12),

              // Elemento PDF simulado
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

              // Contenedor multimedia adaptable (Videos / Imágenes en formato responsivo)
              LayoutBuilder(
                builder: (context, constraints) {
                  // Si la pantalla es ancha (tablet/web), podemos mostrar elementos en fila; si es móvil, en columna o scroll horizontal
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildVideoThumbnail('https://images.unsplash.com/photo-1540420773420-3366772f4999?w=300'),
                        const SizedBox(width: 12),
                        _buildVideoThumbnail('https://images.unsplash.com/photo-1498837167922-ddd27525d352?w=300'),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // Widget auxiliar para las miniaturas de video responsivas
  Widget _buildVideoThumbnail(String imageUrl) {
    return Container(
      width: 260,
      height: 150,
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
          padding: const EdgeInsets.all(12),
          child: const Icon(Icons.play_arrow, color: Colors.white, size: 30),
        ),
      ),
    );
  }
}