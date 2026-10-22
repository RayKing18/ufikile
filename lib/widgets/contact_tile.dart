import 'package:flutter/material.dart';
import '../models/contact_model.dart';
import '../core/theme/app_theme.dart';

/// Card widget rendering emergency contact details with action callbacks.
class ContactTile extends StatelessWidget {
  final Contact contact;
  final VoidCallback? onSetPrimary;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const ContactTile({
    super.key,
    required this.contact,
    this.onSetPrimary,
    this.onDelete,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.deepCharcoal,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: contact.isPrimary
              ? AppColors.electricLime
              : AppColors.borderOutline,
          width: contact.isPrimary ? 1.5 : 1.0,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 8,
        ),
        leading: CircleAvatar(
          backgroundColor: contact.isPrimary
              ? AppColors.electricLime
              : AppColors.cardSurfaceLight,
          foregroundColor: contact.isPrimary
              ? AppColors.pitchBlack
              : AppColors.textPrimary,
          child: Text(
            contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                contact.name,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (contact.isPrimary)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.electricLime.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.electricLime,
                    width: 1,
                  ),
                ),
                child: const Text(
                  "PRIMARY",
                  style: TextStyle(
                    color: AppColors.electricLime,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            "${contact.relationship} • ${contact.phoneNumber}",
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
          color: AppColors.cardSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.borderOutline),
          ),
          onSelected: (value) {
            if (value == 'primary' && onSetPrimary != null) {
              onSetPrimary!();
            } else if (value == 'edit' && onEdit != null) {
              onEdit!();
            } else if (value == 'delete' && onDelete != null) {
              onDelete!();
            }
          },
          itemBuilder: (context) => [
            if (!contact.isPrimary)
              const PopupMenuItem(
                value: 'primary',
                child: Row(
                  children: [
                    Icon(Icons.star, color: AppColors.electricLime, size: 18),
                    SizedBox(width: 10),
                    Text('Set as Primary'),
                  ],
                ),
              ),
            if (onEdit != null)
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, color: AppColors.textPrimary, size: 18),
                    SizedBox(width: 10),
                    Text('Edit Contact'),
                  ],
                ),
              ),
            if (onDelete != null)
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: AppColors.vividCrimson, size: 18),
                    SizedBox(width: 10),
                    Text('Delete Contact', style: TextStyle(color: AppColors.vividCrimson)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
