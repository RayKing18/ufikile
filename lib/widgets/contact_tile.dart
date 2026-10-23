import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';
import '../models/contact_model.dart';

class ContactTile extends StatelessWidget {
  final Contact contact;
  final ValueChanged<bool>? onTogglePrimary;
  final VoidCallback onDelete;

  const ContactTile({
    super.key,
    required this.contact,
    this.onTogglePrimary,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.deepCharcoal,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: contact.isPrimary
              ? AppTheme.electricLime.withValues(alpha: 0.4)
              : AppTheme.mediumGrey.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: contact.isPrimary
                ? AppTheme.electricLime.withValues(alpha: 0.2)
                : AppTheme.pitchBlack,
            child: Icon(
              Icons.person,
              color: contact.isPrimary ? AppTheme.electricLime : AppTheme.mediumGrey,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.name,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${contact.phoneNumber} • ${contact.relationship}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppTheme.mediumGrey,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              contact.isPrimary ? Icons.star_rounded : Icons.star_border_rounded,
              color: contact.isPrimary ? AppTheme.electricLime : AppTheme.mediumGrey,
            ),
            onPressed: () => onTogglePrimary?.call(!contact.isPrimary),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.vividCrimson),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
