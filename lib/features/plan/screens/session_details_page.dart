
import 'dart:async';
import 'package:flutter/material.dart';

class SessionDetailsPage extends StatefulWidget {
  const SessionDetailsPage({super.key});

  @override
  State<SessionDetailsPage> createState() => _SessionDetailsPageState();
}

class _SessionDetailsPageState extends State<SessionDetailsPage> {
  final TextEditingController _notesController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _notesController.dispose();
    super.dispose();
  }

  void _onNotesChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(seconds: 2), () {
      _saveNotes(value);
    });
  }

  void _saveNotes(String notes) {
    // Aquí iría tu lógica de guardado en base de datos o almacenamiento local.
    print("Notas autoguardadas: $notes");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        "Session Details",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48), // Para equilibrar el icono de atrás
                ],
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFF2A38D)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text("Upcoming", style: TextStyle(color: Color(0xFFF2A38D), fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 24),
              const CircleAvatar(radius: 50, backgroundImage: NetworkImage("https://via.placeholder.com/150")), // Reemplazar con imagen real
              const SizedBox(height: 24),
              const Text(
                "Video call: Healthy & Nutrition\nwith “Maria Rios - Nutritional Coach”",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
              ),
              const SizedBox(height: 24),
              const Align(alignment: Alignment.centerLeft, child: Text("Description", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color:Colors.black))),
              const SizedBox(height: 8),
              const Text(
                "Follow-up session to review nutrition plan progress and weekly adjustments.",
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 8),
              const Align(alignment: Alignment.centerLeft, child: Text("Friday, July 5 • 5:30 PM", style: TextStyle(color: Colors.grey, fontSize: 14))),
              const SizedBox(height: 24),
              const Align(alignment: Alignment.centerLeft, child: Text("Add previous notes", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black))),
              const SizedBox(height: 12),
              Container(
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: TextField(
                  controller: _notesController,
                  onChanged: _onNotesChanged,
                  maxLines: null,
                  decoration: const InputDecoration(
                    hintText: "You can add preliminary notes or questions here...",
                    contentPadding: EdgeInsets.all(16),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none, // Elimina el borde cuando no está seleccionado
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF2A38D),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    // Acción para unirse a la videollamada
                  },
                  child: const Text("Join the meeting", style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
