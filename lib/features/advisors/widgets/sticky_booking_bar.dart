import 'package:flutter/material.dart';

class StickyBookingBar extends StatelessWidget {
  final double price;
  final String? priceLabel;
  final int durationMinutes;
  final Color primaryColor;
  final Color textColor;
  final Color backgroundColor;
  final VoidCallback onBookPressed;
  final String? buttonLabel;

  const StickyBookingBar({
    super.key,
    required this.price,
    this.priceLabel,
    required this.durationMinutes,
    required this.primaryColor,
    required this.textColor,
    required this.backgroundColor,
    required this.onBookPressed,
    this.buttonLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: backgroundColor,
          // --- AQUÍ ESTÁ EL REDONDEADO DE LAS ESQUINAS SUPERIORES ---
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(24.0),
          ),
          // -----------------------------------------------------------
          border: Border(top: BorderSide(color: Colors.black.withValues(alpha: 0.05))),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Price',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: textColor.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${priceLabel ?? '\$$price'} / $durationMinutes min',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 46),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  onPressed: onBookPressed,
                  child: Text(
                    buttonLabel ?? 'Book Carla Now',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
