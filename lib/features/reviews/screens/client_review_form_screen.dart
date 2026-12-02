import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class ClientReviewSubmission {
  const ClientReviewSubmission({required this.rating, this.comment = ''});

  final int rating;
  final String comment;
}

class ClientReviewFormScreen extends StatefulWidget {
  const ClientReviewFormScreen({
    super.key,
    required this.advisorName,
    required this.advisorProfession,
    required this.sessionDate,
    this.durationMinutes = 45,
    this.initialReview,
  });

  final String advisorName;
  final String advisorProfession;
  final String sessionDate;
  final int durationMinutes;
  final ClientReviewSubmission? initialReview;

  @override
  State<ClientReviewFormScreen> createState() => _ClientReviewFormScreenState();
}

class _ClientReviewFormScreenState extends State<ClientReviewFormScreen> {
  static const _ratingLabels = [
    '',
    'Muy mala',
    'Mala',
    'Regular',
    'Muy buena',
    'Excelente',
  ];

  late int _rating = widget.initialReview?.rating ?? 0;
  late final TextEditingController _commentController = TextEditingController(
    text: widget.initialReview?.comment ?? '',
  );

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una calificación de estrellas.')),
      );
      return;
    }
    Navigator.pop(
      context,
      ClientReviewSubmission(
        rating: _rating,
        comment: _commentController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialReview != null;
    return Scaffold(
      backgroundColor: AppColors.homeBackground,
      appBar: AppBar(
        backgroundColor: AppColors.homeBackground,
        foregroundColor: AppColors.primaryButton,
        elevation: 0,
        centerTitle: true,
        title: Text(isEditing ? 'Editar reseña' : 'Calificar asesoría'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                children: [
                  _ReviewedSessionCard(
                    advisorName: widget.advisorName,
                    profession: widget.advisorProfession,
                    date: widget.sessionDate,
                    durationMinutes: widget.durationMinutes,
                  ),
                  const SizedBox(height: 29),
                  const Text(
                    '¿Cómo fue tu asesoría?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.primaryButton,
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Elige una calificación de 1 a 5 estrellas',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 18),
                  Semantics(
                    label: _rating == 0
                        ? 'Sin calificación seleccionada'
                        : '$_rating de 5 estrellas, ${_ratingLabels[_rating]}',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final value = index + 1;
                        return IconButton(
                          onPressed: () => setState(() => _rating = value),
                          tooltip: '$value ${value == 1 ? 'estrella' : 'estrellas'}',
                          visualDensity: VisualDensity.compact,
                          iconSize: 43,
                          color: value <= _rating
                              ? AppColors.accentPink
                              : const Color(0xFFBBA99F),
                          icon: Icon(
                            value <= _rating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                          ),
                        );
                      }),
                    ),
                  ),
                  if (_rating > 0) ...[
                    const SizedBox(height: 4),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.accentPinkSoft.withValues(alpha: .42),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Text(
                          _ratingLabels[_rating],
                          style: const TextStyle(
                            color: AppColors.primaryButton,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 25),
                  const Text(
                    'Comentario (opcional)',
                    style: TextStyle(
                      color: AppColors.primaryButton,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _commentController,
                    maxLength: 500,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: '¿Qué te gustaría compartir sobre la sesión?',
                      hintStyle: const TextStyle(color: AppColors.inputHint),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(15),
                      counterStyle: const TextStyle(color: AppColors.textSecondary),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.inputBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.inputBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.accentPink),
                      ),
                    ),
                  ),
                  const Text(
                    'Puedes enviar solo tu calificación si prefieres.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1E9E2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.person_outline_rounded,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            'Tu reseña aparecerá en el perfil de ${widget.advisorName}.',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentPink,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    isEditing ? 'Guardar cambios' : 'Enviar reseña',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewedSessionCard extends StatelessWidget {
  const _ReviewedSessionCard({
    required this.advisorName,
    required this.profession,
    required this.date,
    required this.durationMinutes,
  });

  final String advisorName;
  final String profession;
  final String date;
  final int durationMinutes;

  @override
  Widget build(BuildContext context) {
    final initials = advisorName.trim().split(RegExp(r'\s+'));
    final avatarText = initials.length > 1
        ? '${initials.first[0]}${initials.last[0]}'.toUpperCase()
        : advisorName.substring(0, 1).toUpperCase();
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryButton.withValues(alpha: .06),
            blurRadius: 13,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: AppColors.accentPinkSoft,
            child: Text(
              avatarText,
              style: const TextStyle(
                color: AppColors.primaryButton,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  advisorName,
                  style: const TextStyle(
                    color: AppColors.primaryButton,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  profession,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 7),
                Text(
                  'Sesión completada · $date · $durationMinutes min',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF3E6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Color(0xFF4B773E),
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}
