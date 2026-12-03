import 'package:flutter/material.dart';

import '../../reviews/data/review_demo_store.dart';
import '../models/advisor_model.dart';
import '../widgets/specialty_chip.dart';
import '../widgets/review_card.dart';
import '../widgets/day_item.dart';
import '../widgets/sticky_booking_bar.dart';
import '../widgets/full_calendar_modal.dart';

class AdvisorProfileScreen extends StatelessWidget {
  final Advisor? advisor;
  final bool isHired; // Si ya está contratado, ocultamos la barra de reservas y los slots de agenda

  const AdvisorProfileScreen({
    super.key,
    this.advisor,
    this.isHired = false,
  });

  String _priceLabel(Advisor advisor) {
    final enteredPrice = advisor.priceDisplay?.trim();
    if (enteredPrice != null && enteredPrice.isNotEmpty) {
      return '${advisor.currency} $enteredPrice';
    }
    final value = advisor.price % 1 == 0
        ? advisor.price.toStringAsFixed(0)
        : advisor.price.toStringAsFixed(2);
    return advisor.currency == 'USD' ? '\$$value' : '${advisor.currency} $value';
  }

  @override
  Widget build(BuildContext context) {
    final currentAdvisor = advisor ?? Advisor(
      name: 'Carla Ruiz',
      role: 'Astrology Expert',
      rating: 4.9,
      reviewCount: 128,
      avatarUrl: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=300&q=80',
      about: 'Vedic Astrology is expertised with expertsing consultars bosking, accesses rie, roonirection, and doss, advice, Tarot Reading, Life Path Guidance, relationship expertived.',
      specialities: ['Vedic Astrology', 'Tarot Reading', 'Life Path Guidance', 'Relationship Advice'],
      reviews: [
        AdvisorReview(
          clientName: 'Client Daniel',
          clientAvatar: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=100&q=80',
          rating: 5.0,
          comment: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit...',
        ),
         AdvisorReview(
          clientName: 'Client Sarah',
          clientAvatar: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?auto=format&fit=crop&w=100&q=80',
          rating: 4.8,
          comment: 'Insightful session, highly recommended!',
        ),
      ],
      price: 150,
      durationMinutes: 45,
      yearsExperience: 8,
      experience: const [
        AdvisorExperience(
          position: 'Professional astrologer',
          organization: 'Independent practice',
          period: '2019–Present',
          description: 'One-to-one readings focused on personal direction and relationships.',
        ),
        AdvisorExperience(
          position: 'Astrology consultant',
          organization: 'Casa Astral',
          period: '2016–2019',
          description: 'Prepared birth chart consultations and guided small group workshops.',
        ),
      ],
      credentials: const [
        AdvisorCredential(
          title: 'Certificate in Vedic Astrology',
          issuer: 'Institute of Vedic Studies',
          year: '2022',
          fileName: 'vedic-astrology-certificate.pdf',
        ),
        AdvisorCredential(
          title: 'Advanced Birth Chart Interpretation',
          issuer: 'Casa Astral Academy',
          year: '2019',
          fileName: 'birth-chart-diploma.pdf',
        ),
      ],
      languages: const ['Spanish', 'English'],
    );

    final sharedReviews = ReviewDemoStore.reviewsFor(currentAdvisor.name);
    final displayedReviews = [
      ...sharedReviews.map(
        (review) => AdvisorReview(
          clientName: review.clientName,
          clientAvatar: review.clientAvatar,
          rating: review.rating.toDouble(),
          comment: review.comment.trim().isEmpty
              ? 'Sin comentario escrito.'
              : review.comment,
        ),
      ),
      ...currentAdvisor.reviews,
    ];
    final reviewSummary = ReviewDemoStore.summaryFor(
      currentAdvisor.name,
      fallbackAverage: currentAdvisor.rating,
      fallbackCount: currentAdvisor.reviewCount,
    );

    const primaryColor = Color(0xFFC47B58); 
    const textColor = Color(0xFF2C1D11);    

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF9D1AE),
              Color(0xFFF9F8F4),
            ],
          ),
        ),
        child: Stack(
          children: [
            SingleChildScrollView(
              // Ajustamos el padding inferior dinámicamente: si ya está contratado, no dejamos espacio para la barra fija
              padding: EdgeInsets.fromLTRB(20.0, 60.0, 20.0, isHired ? 40.0 : 140.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: textColor),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Meet the Expert',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Sección de Perfil y Marco de Foto
                  Center(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFB29072),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 45,
                            backgroundImage: currentAdvisor.avatarBytes != null
                                ? MemoryImage(currentAdvisor.avatarBytes!)
                                : currentAdvisor.avatarUrl.isNotEmpty
                                ? NetworkImage(currentAdvisor.avatarUrl)
                                : null,
                            backgroundColor: Colors.transparent,
                            child: currentAdvisor.avatarBytes == null &&
                                    currentAdvisor.avatarUrl.isEmpty
                                ? Text(
                                    currentAdvisor.name.isEmpty
                                        ? '?'
                                        : currentAdvisor.name[0].toUpperCase(),
                                    style: const TextStyle(
                                      color: primaryColor,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          currentAdvisor.name,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currentAdvisor.role,
                          style: const TextStyle(fontSize: 14, color: Colors.black54),
                        ),
                        if (currentAdvisor.yearsExperience > 0) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.72),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.work_outline, size: 15, color: primaryColor),
                                const SizedBox(width: 6),
                                Text(
                                  '${currentAdvisor.yearsExperience} years of experience',
                                  style: const TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              reviewSummary.averageRating.toStringAsFixed(1),
                              style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFFC77D5C), fontSize: 14)
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.star, size: 16, color: Color(0xFFC77D5C)),
                            const SizedBox(width: 6),
                            Text(
                              '(${reviewSummary.totalReviews} reviews)',
                              style: const TextStyle(color: Color(0xFFC77D5C), fontSize: 13, fontWeight: FontWeight.w500)
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  
                  Text(
                    'About ${currentAdvisor.name.split(' ').first}', 
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentAdvisor.about,
                    style: TextStyle(fontSize: 14, color: textColor.withOpacity(0.65), height: 1.6),
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                      child: const Text(
                        'Read More',
                        style: TextStyle(color: primaryColor, fontWeight: FontWeight.w600, fontSize: 13, decoration: TextDecoration.underline),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (currentAdvisor.experience.isNotEmpty) ...[
                    const Text('Professional experience', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
                    const SizedBox(height: 10),
                    ...currentAdvisor.experience.map(
                      (item) => _ProfessionalExperienceCard(experience: item),
                    ),
                    const SizedBox(height: 18),
                  ],

                  if (currentAdvisor.credentials.isNotEmpty) ...[
                    const Text('Diplomas & certificates', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
                    const SizedBox(height: 10),
                    ...currentAdvisor.credentials.map(
                      (credential) => _PublicCredentialCard(credential: credential),
                    ),
                    const SizedBox(height: 18),
                  ],
                  
                  const Text('Specialities', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10.0,
                    runSpacing: 10.0,
                    children: currentAdvisor.specialities
                        .map<Widget>((spec) => SpecialtyChip(
                              label: spec, 
                              color: const Color(0xFFC77D5C),
                            ))
                        .toList(),
                  ),
                  if (currentAdvisor.languages.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text('Languages', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: currentAdvisor.languages
                          .map(
                            (language) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.82),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFFE9D9CE)),
                              ),
                              child: Text(
                                language,
                                style: const TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 28),
                  
                  const Text('Reviews', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
                  const SizedBox(height: 2),
                  Text('What client say', style: TextStyle(fontSize: 13, color: textColor.withOpacity(0.5))),
                  const SizedBox(height: 12),
                  
                  // Validación si la lista de reviews está vacía
                  if (displayedReviews.isEmpty)
                    Container(
                      height: 140,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'No reviews yet.',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: textColor.withOpacity(0.6),
                        ),
                      ),
                    )
                  else ...[
                    SizedBox(
                      height: 140,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: displayedReviews.length,
                        itemBuilder: (context, index) {
                          final review = displayedReviews[index];
                          return Padding(
                            padding: const EdgeInsets.only(right: 12.0),
                            child: ReviewCard(
                              clientName: review.clientName,
                              avatarUrl: review.clientAvatar,
                              comment: review.comment,
                              rating: review.rating,
                              primaryColor: const Color(0xFFE29547),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'View All Reviews',
                        style: TextStyle(color: primaryColor, fontWeight: FontWeight.w600, fontSize: 13, decoration: TextDecoration.underline),
                      ),
                    ),
                  ],
                  
                  // Se oculta la selección de fechas y horarios si el asesor ya está contratado
                  if (!isHired) ...[
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Next Available Slot', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
                        GestureDetector(
                          onTap: () => _showFullCalendarModal(context, primaryColor, textColor),
                          child: const Text(
                            'See All',
                            style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 13, decoration: TextDecoration.underline),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          DayItem(day: 'Sun', date: '28', isSelected: false, isAvailable: false, textColor: textColor),
                          DayItem(day: 'Mon', date: '20', isSelected: false, isAvailable: true, textColor: textColor),
                          DayItem(day: 'Tue', date: '20', isSelected: false, isAvailable: false, textColor: textColor),
                          DayItem(day: 'Wed', date: '21', isSelected: true, isAvailable: true, activeColor: primaryColor, textColor: textColor),
                          DayItem(day: 'Thu', date: '19', isSelected: false, isAvailable: true, textColor: textColor),
                          DayItem(day: 'Fri', date: '16', isSelected: false, isAvailable: false, textColor: textColor),
                          DayItem(day: 'Sat', date: '17', isSelected: false, isAvailable: true, textColor: textColor),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: primaryColor.withOpacity(0.4)),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.access_time, size: 16, color: primaryColor),
                          const SizedBox(width: 8),
                          Text('Wed, Oct 29 - 10:00 AM', style: TextStyle(color: textColor, fontWeight: FontWeight.w500, fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            
            // La barra inferior fija solo se muestra si NO está contratado
            if (!isHired)
              StickyBookingBar(
                price: currentAdvisor.price,
                priceLabel: _priceLabel(currentAdvisor),
                durationMinutes: currentAdvisor.durationMinutes,
                primaryColor: primaryColor,
                textColor: textColor,
                backgroundColor: const Color(0xFFF9F8F4).withOpacity(0.9),
                buttonLabel: 'Book ${currentAdvisor.name.split(' ').first} Now',
                onBookPressed: () {},
              ),
          ],
        ),
      ),
    );
  }

  void _showFullCalendarModal(BuildContext context, Color primaryColor, Color textColor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF9EFE6),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return FullCalendarModal(
          primaryColor: primaryColor,
          textColor: textColor,
          onConfirm: (day, timeSlot) {},
        );
      },
    );
  }
}

class _ProfessionalExperienceCard extends StatelessWidget {
  const _ProfessionalExperienceCard({required this.experience});

  final AdvisorExperience experience;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 9),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.82),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFE9D9CE)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFF9E8DC),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.work_outline, color: Color(0xFFC47B58), size: 20),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(experience.position, style: const TextStyle(color: Color(0xFF2C1D11), fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text('${experience.organization} · ${experience.period}', style: const TextStyle(color: Colors.black54, fontSize: 12)),
              const SizedBox(height: 7),
              Text(experience.description, style: const TextStyle(color: Color(0xFF685B52), fontSize: 12, height: 1.4)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _PublicCredentialCard extends StatelessWidget {
  const _PublicCredentialCard({required this.credential});

  final AdvisorCredential credential;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 9),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.82),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFE9D9CE)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFF9E8DC),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.workspace_premium_outlined, color: Color(0xFFC47B58), size: 20),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(credential.title, style: const TextStyle(color: Color(0xFF2C1D11), fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(
                credential.year.trim().isEmpty
                    ? credential.issuer
                    : '${credential.issuer} · ${credential.year}',
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
              if (credential.fileName != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.attach_file, color: Color(0xFFC47B58), size: 15),
                    const SizedBox(width: 3),
                    Expanded(child: Text(credential.fileName!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF8B5B43), fontSize: 11))),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}
